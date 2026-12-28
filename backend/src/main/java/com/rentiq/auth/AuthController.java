package com.rentiq.auth;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
class AuthController {
    record NewCompany(@NotBlank @Size(max = 80) String name,
                      @NotNull @Pattern(regexp = "GOMA|KINSHASA") String city) {}

    // 72 bytes is bcrypt's limit.
    record Registration(@NotBlank @Size(max = 80) String fullName,
                        @NotBlank @Email @Size(max = 200) String email,
                        @NotBlank @Size(max = 30) String phone,
                        @NotNull @Size(min = 8, max = 72) String password,
                        @Valid NewCompany company) {}

    record Login(@NotBlank String email, @NotBlank String password) {}

    record User(long id, String fullName, String email, String phone, String companyName) {}

    record Session(String token, User user) {}

    private final AuthService auth;

    AuthController(AuthService auth) {
        this.auth = auth;
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    Session register(@Valid @RequestBody Registration body) {
        return auth.register(body);
    }

    @PostMapping("/login")
    Session login(@Valid @RequestBody Login body) {
        return auth.login(body);
    }
}
