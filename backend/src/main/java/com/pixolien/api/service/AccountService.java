package com.pixolien.api.service;

import com.pixolien.api.dto.Requests;
import com.pixolien.api.dto.Views;
import com.pixolien.api.repository.GamerRepository;
import com.pixolien.api.repository.GamerRepository.Credentials;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Base64;
import java.util.HexFormat;
import java.util.Locale;
import java.util.Optional;
import java.util.UUID;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AccountService {

    private static final Duration SESSION = Duration.ofDays(30);

    private final GamerRepository gamers;
    private final PasswordEncoder passwords;
    private final LoginThrottle throttle;
    private final SecureRandom random = new SecureRandom();
    private final String unknownAccountHash;

    public AccountService(GamerRepository gamers, PasswordEncoder passwords, LoginThrottle throttle) {
        this.gamers = gamers;
        this.passwords = passwords;
        this.throttle = throttle;
        this.unknownAccountHash = passwords.encode("compte-inconnu");
    }

    @Transactional
    public Views.Session register(Requests.Register form) {
        checkLength(form.password());
        try {
            return open(gamers.insert(form, normalize(form.email()), passwords.encode(form.password())));
        } catch (DuplicateKeyException e) {
            throw new ApiException(HttpStatus.CONFLICT, "already-used", "Ce pseudo ou cet e-mail est déjà utilisé.");
        }
    }

    public Views.Session login(Requests.Login form) {
        String email = normalize(form.email());
        throttle.check(email);
        Optional<Credentials> found = gamers.credentialsByEmail(email);
        // Même durée de calcul que le compte existe ou non.
        boolean valid = matches(form.password(), found.map(Credentials::passwordHash).orElse(unknownAccountHash));
        if (found.isEmpty() || !valid) {
            throttle.failed(email);
            throw new ApiException(HttpStatus.UNAUTHORIZED, "bad-credentials", "E-mail ou mot de passe incorrect.");
        }
        throttle.succeeded(email);
        return open(found.get().id());
    }

    public Optional<UUID> gamerFor(String token) {
        return gamers.gamerByToken(hash(token));
    }

    public void logout(String token) {
        gamers.deleteToken(hash(token));
    }

    public void delete(UUID me, String password) {
        String key = me.toString();
        throttle.check(key);
        if (!gamers.credentialsById(me).map(c -> matches(password, c.passwordHash())).orElse(false)) {
            throttle.failed(key);
            throw new ApiException(HttpStatus.FORBIDDEN, "bad-password", "Mot de passe incorrect.");
        }
        gamers.delete(me);
    }

    private Views.Session open(UUID id) {
        byte[] bytes = new byte[32];
        random.nextBytes(bytes);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        Instant expiresAt = Instant.now().plus(SESSION).truncatedTo(ChronoUnit.SECONDS);
        gamers.saveToken(hash(token), id, expiresAt);
        return new Views.Session(token, expiresAt, gamers.me(id));
    }

    private boolean matches(String password, String hash) {
        return password.getBytes(StandardCharsets.UTF_8).length <= 72 && passwords.matches(password, hash);
    }

    private static void checkLength(String password) {
        if (password.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw ApiException.invalid("Ce mot de passe est trop long.");
        }
    }

    private static String normalize(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }

    private static String hash(String token) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256")
                    .digest(token.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
