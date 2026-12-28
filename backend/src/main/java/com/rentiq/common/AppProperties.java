package com.rentiq.common;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties("app")
public record AppProperties(
        @NotNull @Size(min = 32) String jwtSecret,
        @NotNull @Positive BigDecimal usdCdfRate,
        List<String> allowedOrigins) {

    /** Rounded up to 100 francs, since smaller notes are rarely used. */
    public BigDecimal toCdf(BigDecimal usd) {
        return usd.multiply(usdCdfRate).divide(BigDecimal.valueOf(100), 0, RoundingMode.CEILING)
                .multiply(BigDecimal.valueOf(100));
    }
}
