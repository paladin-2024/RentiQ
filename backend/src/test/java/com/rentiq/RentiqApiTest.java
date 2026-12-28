package com.rentiq;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;
import org.testcontainers.postgresql.PostgreSQLContainer;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

@AutoConfigureMockMvc
@SpringBootTest(properties = {
        "app.jwt-secret=test-secret-test-secret-test-secret", "app.usd-cdf-rate=2503", "app.allowed-origins="})
class RentiqApiTest {
    @TestConfiguration
    static class Database {
        @Bean
        @ServiceConnection
        PostgreSQLContainer postgres() {
            return new PostgreSQLContainer("postgres:16-alpine");
        }
    }

    private static final LocalDate START = LocalDate.now().plusDays(10);

    record Reply(int status, JsonNode body) {}

    @Autowired MockMvc mvc;
    @Autowired JsonMapper json;
    @Autowired JdbcClient db;

    String renter;
    String company;
    long car;

    @BeforeEach
    void aCompanyWithOneCar() throws Exception {
        renter = register(null);
        company = register("GOMA");
        assertThat(call("POST", "/api/company/cars", company, CAR.formatted("p1", 75)).status()).isEqualTo(201);
        car = call("GET", "/api/company/cars", company, null).body().get(0).get("id").asLong();
    }

    @Test
    void pricesABookingInBothCurrencies() throws Exception {
        var booking = book(renter, START, START.plusDays(3));
        assertThat(booking.status()).isEqualTo(201);
        assertThat(booking.body().get("totalUsd").asInt()).isEqualTo(225);
        assertThat(booking.body().get("totalCdf").asInt()).isEqualTo(563_400); // 187,725 a day, rounded up to 187,800
        assertThat(booking.body().get("status").asString()).isEqualTo("PENDING");
    }

    @Test
    void neverDoubleBooksEvenWhenRequestsRace() throws Exception {
        List<Callable<Reply>> race = java.util.Collections.nCopies(12, () -> book(renter, START, START.plusDays(3)));
        try (var pool = Executors.newFixedThreadPool(12)) {
            var statuses = pool.invokeAll(race).stream().map(f -> f.resultNow().status()).sorted().toList();
            assertThat(statuses).startsWith(201).filteredOn(s -> s == 409).hasSize(11);
        }
        assertThat(book(renter, START.plusDays(2), START.plusDays(5)).body().get("code").asString()).isEqualTo("DATES_TAKEN");
        // The return day is free for the next renter.
        assertThat(book(renter, START.plusDays(3), START.plusDays(5)).status()).isEqualTo(201);
    }

    @Test
    void searchReportsAvailabilityForTheChosenDates() throws Exception {
        book(renter, START, START.plusDays(3));
        assertThat(availableOn(START.plusDays(1), START.plusDays(2))).isFalse();
        assertThat(availableOn(START.plusDays(3), START.plusDays(4))).isTrue();
        assertThat(call("GET", "/api/cars?city=GOMA&from=" + START, null, null).status()).isEqualTo(422);
    }

    @Test
    void rejectsPastEmptyAndReversedDates() throws Exception {
        assertThat(book(renter, LocalDate.now().minusDays(3), START).status()).isEqualTo(422);
        assertThat(book(renter, START, START).status()).isEqualTo(422);
        assertThat(book(renter, START, START.minusDays(1)).status()).isEqualTo(422);
    }

    @Test
    void companiesCannotTouchEachOther() throws Exception {
        long booking = book(renter, START, START.plusDays(1)).body().get("id").asLong();
        var other = register("KINSHASA");
        assertThat(call("GET", "/api/company/bookings", other, null).body()).isEmpty();
        assertThat(call("POST", "/api/company/bookings/" + booking + "/confirm", other, null).status()).isEqualTo(409);
        assertThat(call("PUT", "/api/company/cars/" + car, other, CAR.formatted("p1", 1)).status()).isEqualTo(404);
        assertThat(call("POST", "/api/company/bookings/" + booking + "/confirm", company, null).status()).isEqualTo(200);
        assertThat(call("POST", "/api/company/bookings/" + booking + "/decline", company, null).status()).isEqualTo(409);
    }

    @Test
    void rentersCannotTouchEachOtherOrCompanyData() throws Exception {
        long booking = book(renter, START, START.plusDays(1)).body().get("id").asLong();
        var other = register(null);
        assertThat(call("GET", "/api/bookings", other, null).body()).isEmpty();
        assertThat(call("POST", "/api/bookings/" + booking + "/cancel", other, null).status()).isEqualTo(409);
        assertThat(call("GET", "/api/company/bookings", renter, null).status()).isEqualTo(403);
        assertThat(call("GET", "/api/bookings", null, null).status()).isEqualTo(401);
        assertThat(call("POST", "/api/bookings/" + booking + "/cancel", renter, null).status()).isEqualTo(200);
        assertThat(book(renter, START, START.plusDays(1)).status()).isEqualTo(201);
    }

    @Test
    void unansweredRequestsExpireAndFreeTheCar(@Autowired org.springframework.context.ApplicationContext app) throws Exception {
        book(renter, START, START.plusDays(1));
        db.sql("update booking set created_at = now() - interval '25 hours' where car_id = :id").param("id", car).update();
        var service = app.getBean("bookingService");
        var expire = org.springframework.util.ReflectionUtils.findMethod(
                org.springframework.aop.support.AopUtils.getTargetClass(service), "expireUnanswered");
        expire.setAccessible(true);
        expire.invoke(org.springframework.aop.framework.AopProxyUtils.getSingletonTarget(service));
        assertThat(book(renter, START, START.plusDays(1)).status()).isEqualTo(201);
    }

    @Test
    void refusesBadLoginsAndDuplicateEmails() throws Exception {
        var body = """
                {"fullName":"A","email":"Dup@rentiq.test","phone":"1","password":"long-enough"}""";
        assertThat(call("POST", "/api/auth/register", null, body).status()).isEqualTo(201);
        assertThat(call("POST", "/api/auth/register", null, body).body().get("code").asString()).isEqualTo("EMAIL_TAKEN");
        assertThat(call("POST", "/api/auth/login", null, """
                {"email":"dup@rentiq.test","password":"long-enough"}""").status()).isEqualTo(200);
        assertThat(call("POST", "/api/auth/login", null, """
                {"email":"dup@rentiq.test","password":"wrong"}""").status()).isEqualTo(401);
        assertThat(call("POST", "/api/auth/register", null, "{}").status()).isEqualTo(400);
    }

    private static final String CAR = """
            {"make":"Toyota","model":"RAV4","year":2017,"category":"SUV","seats":5,"automatic":true,
             "fourByFour":true,"plate":"%s","usdPerDay":%d,"listed":true}""";

    private boolean availableOn(LocalDate from, LocalDate to) throws Exception {
        for (var c : call("GET", "/api/cars?city=GOMA&from=" + from + "&to=" + to, null, null).body()) {
            if (c.get("id").asLong() == car) {
                return c.get("available").asBoolean();
            }
        }
        throw new AssertionError("car missing from search");
    }

    private Reply book(String token, LocalDate from, LocalDate to) throws Exception {
        return call("POST", "/api/bookings", token, """
                {"carId":%d,"from":"%s","to":"%s","paymentMethod":"MPESA"}""".formatted(car, from, to));
    }

    private String register(String companyCity) throws Exception {
        var company = companyCity == null ? "null" : "{\"name\":\"C\",\"city\":\"" + companyCity + "\"}";
        return call("POST", "/api/auth/register", null, """
                {"fullName":"Test","email":"%s@rentiq.test","phone":"1","password":"long-enough","company":%s}"""
                .formatted(UUID.randomUUID(), company)).body().get("token").asString();
    }

    private Reply call(String method, String url, String token, String body) throws Exception {
        var request = MockMvcRequestBuilders.request(HttpMethod.valueOf(method), url);
        if (token != null) {
            request.header("Authorization", "Bearer " + token);
        }
        if (body != null) {
            request.contentType(MediaType.APPLICATION_JSON).content(body);
        }
        var response = mvc.perform(request).andReturn().getResponse();
        var text = response.getContentAsString();
        return new Reply(response.getStatus(), text.isEmpty() ? null : json.readTree(text));
    }
}
