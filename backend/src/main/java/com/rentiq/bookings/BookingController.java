package com.rentiq.bookings;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
class BookingController {
    record NewBooking(@NotNull Long carId, @NotNull LocalDate from, @NotNull LocalDate to,
                      @NotNull @Pattern(regexp = "MPESA|AIRTEL|ORANGE|CASH") String paymentMethod) {}

    /** The contact is the company for a renter, and the renter for a company. */
    record Booking(long id, long carId, String make, String model, String category, String plate, long companyId,
                   String contactName, String contactPhone, LocalDate from, LocalDate to, String status,
                   String paymentMethod, BigDecimal totalUsd, BigDecimal totalCdf) {}

    private final BookingService bookings;

    BookingController(BookingService bookings) {
        this.bookings = bookings;
    }

    @PostMapping("/api/bookings")
    @ResponseStatus(HttpStatus.CREATED)
    Booking create(@AuthenticationPrincipal Jwt jwt, @Valid @RequestBody NewBooking body) {
        return bookings.create(userId(jwt), body);
    }

    @GetMapping("/api/bookings")
    List<Booking> mine(@AuthenticationPrincipal Jwt jwt) {
        return bookings.forRenter(userId(jwt));
    }

    @PostMapping("/api/bookings/{id}/cancel")
    void cancel(@AuthenticationPrincipal Jwt jwt, @PathVariable long id) {
        bookings.cancel(userId(jwt), id);
    }

    @GetMapping("/api/company/bookings")
    List<Booking> company(@AuthenticationPrincipal Jwt jwt) {
        return bookings.forCompany(jwt.getClaim("company"));
    }

    @PostMapping("/api/company/bookings/{id}/confirm")
    void confirm(@AuthenticationPrincipal Jwt jwt, @PathVariable long id) {
        bookings.answer(jwt.getClaim("company"), id, "CONFIRMED");
    }

    @PostMapping("/api/company/bookings/{id}/decline")
    void decline(@AuthenticationPrincipal Jwt jwt, @PathVariable long id) {
        bookings.answer(jwt.getClaim("company"), id, "DECLINED");
    }

    private static long userId(Jwt jwt) {
        return Long.parseLong(jwt.getSubject());
    }
}
