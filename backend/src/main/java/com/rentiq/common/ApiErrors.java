package com.rentiq.common;

import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.servlet.mvc.method.annotation.ResponseEntityExceptionHandler;

/** Turns every Spring MVC and {@link ApiException} error into an RFC 9457 problem body. */
@RestControllerAdvice
class ApiErrors extends ResponseEntityExceptionHandler {}
