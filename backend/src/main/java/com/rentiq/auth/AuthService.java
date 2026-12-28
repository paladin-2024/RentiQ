package com.rentiq.auth;

import com.rentiq.auth.AuthController.Login;
import com.rentiq.auth.AuthController.Registration;
import com.rentiq.auth.AuthController.Session;
import com.rentiq.auth.AuthController.User;
import com.rentiq.common.ApiException;
import com.rentiq.common.ApiException.Code;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.Instant;
import java.util.Locale;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
class AuthService {
    private record Credentials(long id, String passwordHash, Long companyId) {}

    private final JdbcClient db;
    private final PasswordEncoder passwords;
    private final JwtEncoder jwt;
    private final String unknownUserHash;

    AuthService(JdbcClient db, PasswordEncoder passwords, JwtEncoder jwt) {
        this.db = db;
        this.passwords = passwords;
        this.jwt = jwt;
        this.unknownUserHash = passwords.encode("unknown-user");
    }

    @Transactional
    Session register(Registration r) {
        // The @Size check counts characters; accents take two bytes each.
        if (r.password().getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new ApiException(Code.BAD_CREDENTIALS);
        }
        Long companyId = r.company() == null ? null : db.sql(
                        "insert into company (name, city, phone) values (:name, :city, :phone) returning id")
                .param("name", r.company().name().trim()).param("city", r.company().city()).param("phone", r.phone().trim())
                .query(Long.class).single();
        try {
            long id = db.sql("""
                            insert into app_user (email, password_hash, full_name, phone, company_id)
                            values (:email, :hash, :name, :phone, :company) returning id""")
                    .param("email", normalize(r.email())).param("hash", passwords.encode(r.password()))
                    .param("name", r.fullName().trim()).param("phone", r.phone().trim()).param("company", companyId)
                    .query(Long.class).single();
            return session(id, companyId);
        } catch (DuplicateKeyException e) {
            throw new ApiException(Code.EMAIL_TAKEN);
        }
    }

    Session login(Login login) {
        var found = db.sql("select id, password_hash, company_id from app_user where email = :email")
                .param("email", normalize(login.email())).query(Credentials.class).optional();
        // Always hash, so response time does not reveal which emails exist.
        boolean ok = passwords.matches(login.password(), found.map(Credentials::passwordHash).orElse(unknownUserHash));
        if (found.isEmpty() || !ok) {
            throw new ApiException(Code.BAD_CREDENTIALS);
        }
        return session(found.get().id(), found.get().companyId());
    }

    private User user(long id) {
        return db.sql("""
                        select u.id, u.full_name, u.email, u.phone, c.name as company_name
                        from app_user u left join company c on c.id = u.company_id where u.id = :id""")
                .param("id", id).query(User.class).optional()
                .orElseThrow(() -> new ApiException(Code.NOT_FOUND));
    }

    private Session session(long userId, Long companyId) {
        var now = Instant.now();
        // shortcut: 7-day tokens cannot be revoked, add refresh tokens before accounts can be suspended
        var claims = JwtClaimsSet.builder().subject(Long.toString(userId)).issuedAt(now)
                .expiresAt(now.plus(Duration.ofDays(7)))
                .claim("scope", companyId == null ? "renter" : "company");
        if (companyId != null) {
            claims.claim("company", companyId);
        }
        var token = jwt.encode(JwtEncoderParameters.from(
                JwsHeader.with(MacAlgorithm.HS256).build(), claims.build())).getTokenValue();
        return new Session(token, user(userId));
    }

    private static String normalize(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }
}
