package com.rentiq.cars;

import com.rentiq.cars.CarController.Car;
import com.rentiq.cars.CarController.CarInput;
import com.rentiq.cars.CarController.Period;
import com.rentiq.common.ApiException;
import com.rentiq.common.ApiException.Code;
import com.rentiq.common.AppProperties;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;

@Service
class CarService {
    private static final String SELECT = """
            select c.*, co.name as company_name, co.city,
                   not exists (select 1 from booking b where b.car_id = c.id and b.status in ('PENDING', 'CONFIRMED')
                               and b.period && daterange(cast(:from as date), cast(:to as date))) as available
            from car c join company co on co.id = c.company_id
            """;

    private final JdbcClient db;
    private final AppProperties props;

    CarService(JdbcClient db, AppProperties props) {
        this.db = db;
        this.props = props;
    }

    // shortcut: returns every car in a city, add paging when a city passes a few hundred
    List<Car> search(String city, LocalDate from, LocalDate to) {
        if ((from == null) != (to == null) || (from != null && !from.isBefore(to))) {
            throw new ApiException(Code.INVALID_DATES);
        }
        // An empty range overlaps nothing, so without dates every car counts as available.
        var start = from == null ? LocalDate.EPOCH : from;
        var end = to == null ? LocalDate.EPOCH : to;
        return withBooked(db.sql(SELECT + "where c.listed and co.city = :city order by available desc, c.usd_per_day, c.id")
                .param("city", city).param("from", start).param("to", end).query(this::map).list());
    }

    Car get(long id) {
        return withBooked(db.sql(SELECT + "where c.listed and c.id = :id")
                .param("id", id).param("from", LocalDate.EPOCH).param("to", LocalDate.EPOCH).query(this::map).list())
                .stream().findFirst().orElseThrow(() -> new ApiException(Code.NOT_FOUND));
    }

    List<Car> fleet(long companyId) {
        return withBooked(db.sql(SELECT + "where c.company_id = :company order by c.make, c.model, c.id")
                .param("company", companyId).param("from", LocalDate.EPOCH).param("to", LocalDate.EPOCH)
                .query(this::map).list());
    }

    void add(long companyId, CarInput car) {
        write("""
                insert into car (company_id, make, model, year, category, seats, automatic, four_by_four, plate, usd_per_day, listed)
                values (:company, :make, :model, :year, :category, :seats, :automatic, :awd, :plate, :usd, :listed)""",
                companyId, 0, car);
    }

    void update(long companyId, long id, CarInput car) {
        int changed = write("""
                update car set make = :make, model = :model, year = :year, category = :category, seats = :seats,
                  automatic = :automatic, four_by_four = :awd, plate = :plate, usd_per_day = :usd, listed = :listed
                where id = :id and company_id = :company""", companyId, id, car);
        if (changed == 0) {
            throw new ApiException(Code.NOT_FOUND);
        }
    }

    private int write(String sql, long companyId, long id, CarInput car) {
        try {
            return db.sql(sql).param("company", companyId).param("id", id)
                    .param("make", car.make().trim()).param("model", car.model().trim()).param("year", car.year())
                    .param("category", car.category()).param("seats", car.seats()).param("automatic", car.automatic())
                    .param("awd", car.fourByFour()).param("plate", car.plate().trim().toUpperCase())
                    .param("usd", car.usdPerDay()).param("listed", car.listed()).update();
        } catch (DuplicateKeyException e) {
            throw new ApiException(Code.PLATE_TAKEN);
        }
    }

    private Car map(ResultSet r, int row) throws SQLException {
        var usd = r.getBigDecimal("usd_per_day");
        return new Car(r.getLong("id"), r.getLong("company_id"), r.getString("company_name"),
                r.getString("city"), r.getString("make"), r.getString("model"), r.getInt("year"), r.getString("category"),
                r.getInt("seats"), r.getBoolean("automatic"), r.getBoolean("four_by_four"), r.getString("plate"),
                r.getBoolean("listed"), usd, props.toCdf(usd), r.getBoolean("available"), List.of());
    }

    /** Adds upcoming booked periods, in one query for the whole list. */
    private List<Car> withBooked(List<Car> cars) {
        if (cars.isEmpty()) {
            return cars;
        }
        record Row(long carId, LocalDate from, LocalDate to) {}
        Map<Long, List<Period>> booked = db.sql("""
                        select car_id, lower(period) as "from", upper(period) as "to" from booking
                        where car_id in (:ids) and status in ('PENDING', 'CONFIRMED') and upper(period) >= current_date
                        order by period""")
                .param("ids", cars.stream().map(Car::id).toList())
                .query((r, i) -> new Row(r.getLong("car_id"), r.getObject("from", LocalDate.class), r.getObject("to", LocalDate.class)))
                .list().stream()
                .collect(Collectors.groupingBy(Row::carId, Collectors.mapping(x -> new Period(x.from(), x.to()), Collectors.toList())));
        return cars.stream().map(c -> new Car(c.id(), c.companyId(), c.companyName(), c.city(), c.make(),
                c.model(), c.year(), c.category(), c.seats(), c.automatic(), c.fourByFour(), c.plate(), c.listed(),
                c.usdPerDay(), c.cdfPerDay(), c.available(), booked.getOrDefault(c.id(), List.of()))).toList();
    }
}
