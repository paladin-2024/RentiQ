package com.rentiq.cars;

import jakarta.validation.Valid;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
class CarController {
    record Car(long id, long companyId, String companyName, String city, String make, String model,
               int year, String category, int seats, boolean automatic, boolean fourByFour, String plate, boolean listed,
               BigDecimal usdPerDay, BigDecimal cdfPerDay, boolean available, List<Period> booked) {}

    /** {@code to} is the return day and is free for the next renter. */
    record Period(LocalDate from, LocalDate to) {}

    record CarInput(@NotBlank @Size(max = 40) String make,
                    @NotBlank @Size(max = 60) String model,
                    @Min(1980) @Max(2100) int year,
                    @NotNull @Pattern(regexp = "SUV|SEDAN|PICKUP|MINIBUS") String category,
                    @Min(1) @Max(60) int seats,
                    boolean automatic,
                    boolean fourByFour,
                    @NotBlank @Size(max = 20) String plate,
                    @NotNull @DecimalMin("1") @DecimalMax("10000") @Digits(integer = 5, fraction = 2) BigDecimal usdPerDay,
                    boolean listed) {}

    private final CarService cars;

    CarController(CarService cars) {
        this.cars = cars;
    }

    @GetMapping("/api/cars")
    List<Car> search(@RequestParam String city, @RequestParam(required = false) LocalDate from,
                     @RequestParam(required = false) LocalDate to) {
        return cars.search(city, from, to);
    }

    @GetMapping("/api/cars/{id}")
    Car get(@PathVariable long id) {
        return cars.get(id);
    }

    @GetMapping("/api/company/cars")
    List<Car> fleet(@AuthenticationPrincipal Jwt jwt) {
        return cars.fleet(jwt.getClaim("company"));
    }

    @PostMapping("/api/company/cars")
    @ResponseStatus(HttpStatus.CREATED)
    void add(@AuthenticationPrincipal Jwt jwt, @Valid @RequestBody CarInput body) {
        cars.add(jwt.getClaim("company"), body);
    }

    @PutMapping("/api/company/cars/{id}")
    void update(@AuthenticationPrincipal Jwt jwt, @PathVariable long id, @Valid @RequestBody CarInput body) {
        cars.update(jwt.getClaim("company"), id, body);
    }
}
