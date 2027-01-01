package com.pixolien.api.service;

import com.pixolien.api.dto.Requests;
import com.pixolien.api.dto.Views;
import com.pixolien.api.repository.EmailCodeRepository.Purpose;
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
import org.springframework.transaction.support.TransactionTemplate;

@Service
public class AccountService {

    private static final Duration SESSION = Duration.ofDays(30);

    private final GamerRepository gamers;
    private final PasswordEncoder passwords;
    private final LoginThrottle throttle;
    private final EmailCodes codes;
    private final TransactionTemplate transaction;
    private final SecureRandom random = new SecureRandom();
    private final String unknownAccountHash;

    public AccountService(GamerRepository gamers, PasswordEncoder passwords, LoginThrottle throttle,
                          EmailCodes codes, TransactionTemplate transaction) {
        this.gamers = gamers;
        this.passwords = passwords;
        this.throttle = throttle;
        this.codes = codes;
        this.transaction = transaction;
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

    /** Sans envoi d'e-mails réglé, tous les comptes passent pour confirmés. */
    public Optional<GamerRepository.Identity> gamerFor(String token) {
        return gamers.gamerByToken(hash(token))
                .map(g -> new GamerRepository.Identity(g.id(), g.verified() || !codes.enabled()));
    }

    public Views.Me me(UUID id) {
        Views.Me me = gamers.me(id);
        return codes.enabled() ? me
                : new Views.Me(me.id(), me.pseudo(), me.email(), me.console(), me.city(), me.bio(), true);
    }

    public void sendVerification(UUID id) {
        Views.Me me = me(id);
        if (!me.emailVerified() && !codes.send(id, me.email(), Purpose.VERIFY)) {
            throw new ApiException(HttpStatus.TOO_MANY_REQUESTS, "too-many-emails",
                    "Un code est déjà parti. Regarde tes spams, ou réessaie dans une minute.");
        }
    }

    public Views.Me verify(UUID id, String code) {
        if (!me(id).emailVerified()) {
            codes.check(id, Purpose.VERIFY, code);
            gamers.markVerified(id);
        }
        return me(id);
    }

    /** Même réponse que le compte existe ou non. */
    public void forgot(String typedEmail) {
        if (!codes.enabled()) {
            throw new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "mail-off",
                    "L'envoi d'e-mails n'est pas encore activé. Réessaie plus tard.");
        }
        String email = normalize(typedEmail);
        gamers.credentialsByEmail(email).ifPresent(c -> codes.send(c.id(), email, Purpose.RESET));
    }

    // Pas de @Transactional sur tout : un essai raté doit rester compté.
    public Views.Session reset(Requests.Reset form) {
        checkLength(form.password());
        String email = normalize(form.email());
        UUID id = gamers.credentialsByEmail(email).map(Credentials::id).orElseThrow(EmailCodes::wrongCode);
        codes.check(id, Purpose.RESET, form.code());
        String passwordHash = passwords.encode(form.password());
        Views.Session session = transaction.execute(status -> {
            gamers.changePassword(id, passwordHash);
            return open(id);
        });
        throttle.succeeded(email);
        return session;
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
        return new Views.Session(token, expiresAt, me(id));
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
