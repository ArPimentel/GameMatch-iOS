package com.pixolien.api.service;

import com.pixolien.api.repository.EmailCodeRepository;
import com.pixolien.api.repository.EmailCodeRepository.Purpose;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

/** Codes à 6 chiffres envoyés par e-mail : valables 15 minutes, 5 essais, une seule utilisation. */
@Service
public class EmailCodes {

    private static final Duration LIFETIME = Duration.ofMinutes(15);

    private final EmailCodeRepository codes;
    private final PasswordEncoder encoder;
    private final Mailer mailer;
    private final SecureRandom random = new SecureRandom();

    public EmailCodes(EmailCodeRepository codes, PasswordEncoder encoder, Mailer mailer) {
        this.codes = codes;
        this.encoder = encoder;
        this.mailer = mailer;
    }

    public boolean enabled() {
        return mailer.enabled();
    }

    /** Faux si un code vient déjà de partir. */
    public boolean send(UUID gamerId, String email, Purpose purpose) {
        String code = String.format("%06d", random.nextInt(1_000_000));
        if (!codes.replace(gamerId, purpose, encoder.encode(code), Instant.now().plus(LIFETIME))) {
            return false;
        }
        boolean reset = purpose == Purpose.RESET;
        mailer.send(email, reset ? "Ton code pour changer de mot de passe" : "Ton code Pixolien", """
                Salut !

                Voici ton code pour %s : %s

                Il est valable 15 minutes. Ne le donne à personne.
                Si tu n'as rien demandé, ignore cet e-mail.

                L'équipe Pixolien
                """.formatted(reset ? "choisir un nouveau mot de passe" : "confirmer ton adresse", code));
        return true;
    }

    public void check(UUID gamerId, Purpose purpose, String code) {
        String hash = codes.attempt(gamerId, purpose).orElseThrow(EmailCodes::wrongCode);
        if (!encoder.matches(code, hash) || !codes.consume(gamerId, purpose, hash)) {
            throw wrongCode();
        }
    }

    public static ApiException wrongCode() {
        return new ApiException(HttpStatus.BAD_REQUEST, "bad-code", "Code incorrect ou expiré.");
    }
}
