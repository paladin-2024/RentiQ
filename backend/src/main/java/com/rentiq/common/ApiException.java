package com.rentiq.common;

import org.springframework.http.HttpStatus;
import org.springframework.web.ErrorResponseException;

/** The app translates {@code code}, so codes are part of the API contract. */
public class ApiException extends ErrorResponseException {
    public enum Code {
        EMAIL_TAKEN(HttpStatus.CONFLICT),
        BAD_CREDENTIALS(HttpStatus.UNAUTHORIZED),
        NOT_FOUND(HttpStatus.NOT_FOUND),
        INVALID_DATES(HttpStatus.UNPROCESSABLE_CONTENT),
        DATES_TAKEN(HttpStatus.CONFLICT),
        BOOKING_CLOSED(HttpStatus.CONFLICT),
        PLATE_TAKEN(HttpStatus.CONFLICT);

        final HttpStatus status;

        Code(HttpStatus status) {
            this.status = status;
        }
    }

    public ApiException(Code code) {
        super(code.status);
        getBody().setProperty("code", code.name());
    }
}
