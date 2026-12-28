package com.rentiq.bookings;

import com.rentiq.bookings.BookingController.Booking;
import com.rentiq.bookings.BookingController.NewBooking;
import com.rentiq.common.ApiException;
import com.rentiq.common.ApiException.Code;
import com.rentiq.common.AppProperties;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.concurrent.TimeUnit;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
class BookingService {
    // The later of DR Congo's two time zones to reach midnight, so "today" is still bookable in both.
    private static final ZoneId ZONE = ZoneId.of("Africa/Kinshasa");
    private static final int MAX_DAYS = 90;
    private static final int MAX_DAYS_AHEAD = 365;

    private static final String SELECT = """
            select b.id, b.car_id, c.make, c.model, c.category, c.plate, c.company_id, %s as contact_name, %s as contact_phone,
                   lower(b.period) as "from", upper(b.period) as "to", b.status, b.payment_method, b.total_usd, b.total_cdf
            from booking b join car c on c.id = b.car_id join company co on co.id = c.company_id
              join app_user u on u.id = b.renter_id
            """;
    private static final String AS_RENTER = SELECT.formatted("co.name", "co.phone");
    private static final String AS_COMPANY = SELECT.formatted("u.full_name", "u.phone");

    private final JdbcClient db;
    private final AppProperties props;

    BookingService(JdbcClient db, AppProperties props) {
        this.db = db;
        this.props = props;
    }

    @Transactional
    Booking create(long renterId, NewBooking b) {
        var today = LocalDate.now(ZONE);
        long days = ChronoUnit.DAYS.between(b.from(), b.to());
        if (b.from().isBefore(today) || days < 1 || days > MAX_DAYS || b.from().isAfter(today.plusDays(MAX_DAYS_AHEAD))) {
            throw new ApiException(Code.INVALID_DATES);
        }
        // Locking the car makes simultaneous requests for it queue up instead of deadlocking on the constraint.
        var usdPerDay = db.sql("select usd_per_day from car where id = :id and listed for update")
                .param("id", b.carId()).query(BigDecimal.class).optional()
                .orElseThrow(() -> new ApiException(Code.NOT_FOUND));
        var total = usdPerDay.multiply(BigDecimal.valueOf(days));
        var totalCdf = props.toCdf(usdPerDay).multiply(BigDecimal.valueOf(days)); // matches the daily price shown
        try {
            long id = db.sql("""
                            insert into booking (car_id, renter_id, period, payment_method, total_usd, total_cdf)
                            values (:car, :renter, daterange(:from, :to), :pay, :usd, :cdf) returning id""")
                    .param("car", b.carId()).param("renter", renterId).param("from", b.from()).param("to", b.to())
                    .param("pay", b.paymentMethod()).param("usd", total).param("cdf", totalCdf)
                    .query(Long.class).single();
            return db.sql(AS_RENTER + "where b.id = :id").param("id", id).query(Booking.class).single();
        } catch (DataIntegrityViolationException e) { // booking_no_overlap
            throw new ApiException(Code.DATES_TAKEN);
        }
    }

    List<Booking> forRenter(long renterId) {
        return db.sql(AS_RENTER + "where b.renter_id = :id order by lower(b.period) desc, b.id desc")
                .param("id", renterId).query(Booking.class).list();
    }

    List<Booking> forCompany(long companyId) {
        return db.sql(AS_COMPANY + "where c.company_id = :id order by lower(b.period), b.id")
                .param("id", companyId).query(Booking.class).list();
    }

    void cancel(long renterId, long id) {
        requireChanged(db.sql("""
                        update booking set status = 'CANCELLED' where id = :id and renter_id = :renter
                        and (status = 'PENDING' or (status = 'CONFIRMED' and lower(period) > :today))""")
                .param("id", id).param("renter", renterId).param("today", LocalDate.now(ZONE)).update());
    }

    void answer(long companyId, long id, String status) {
        requireChanged(db.sql("""
                        update booking b set status = :status from car c
                        where b.id = :id and b.status = 'PENDING' and c.id = b.car_id and c.company_id = :company""")
                .param("id", id).param("company", companyId).param("status", status).update());
    }

    /** Unanswered requests would otherwise keep a car blocked forever. */
    @Scheduled(fixedDelay = 10, timeUnit = TimeUnit.MINUTES)
    void expireUnanswered() {
        db.sql("""
                        update booking set status = 'EXPIRED' where status = 'PENDING'
                        and (created_at < now() - interval '24 hours' or lower(period) < :today)""")
                .param("today", LocalDate.now(ZONE)).update();
    }

    private static void requireChanged(int rows) {
        if (rows == 0) {
            throw new ApiException(Code.BOOKING_CLOSED);
        }
    }
}
