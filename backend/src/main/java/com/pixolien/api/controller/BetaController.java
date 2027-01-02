package com.pixolien.api.controller;

import com.pixolien.api.dto.Requests;
import com.pixolien.api.repository.BetaSignupRepository;
import com.pixolien.api.service.ApiException;
import jakarta.validation.Valid;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.Base64;
import java.util.stream.Collectors;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** Formulaire bêta du site, et la liste des inscrits, réservée à qui a la clé BETA_ADMIN_KEY. */
@RestController
public class BetaController {

    private static final long MAX_SIGNUPS = 5_000;
    private static final MediaType TEXT = new MediaType(MediaType.TEXT_PLAIN, StandardCharsets.UTF_8);
    private static final DateTimeFormatter DAY =
            DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm").withZone(ZoneId.of("Europe/Paris"));

    private final BetaSignupRepository signups;
    private final String adminKey;

    public BetaController(BetaSignupRepository signups, @Value("${beta.admin-key}") String adminKey) {
        this.signups = signups;
        this.adminKey = adminKey.trim();
    }

    @PostMapping("/beta")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void signUp(@Valid @RequestBody Requests.BetaSignup form) {
        if (signups.count() >= MAX_SIGNUPS) {
            throw new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "beta-full", "Les inscriptions sont fermées.");
        }
        signups.add(form);
    }

    // Ouvert dans un navigateur : il demande un identifiant (libre) et un mot de passe (la clé).
    @GetMapping("/beta")
    public ResponseEntity<String> list(@RequestHeader(value = HttpHeaders.AUTHORIZATION, required = false) String login) {
        if (!allowed(login)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .header(HttpHeaders.WWW_AUTHENTICATE, "Basic realm=\"Pixolien\", charset=\"UTF-8\"")
                    .contentType(TEXT).body("Accès réservé.");
        }
        var all = signups.all();
        return ResponseEntity.ok().contentType(TEXT).body("Inscrits à la bêta Pixolien : " + all.size() + "\n\n"
                + all.stream().map(BetaController::describe).collect(Collectors.joining("\n\n")));
    }

    private static String describe(BetaSignupRepository.Signup s) {
        return "%s  %s  <%s>\n%s, %s, iPhone : %s, échange à Lille : %s%s".formatted(
                DAY.format(s.createdAt()), s.pseudo(), s.email(), s.city(), s.console(),
                s.wantsIphone() ? "oui" : "non", s.wantsExchange() ? "oui" : "non",
                s.feedback().isEmpty() ? "" : "\nMessage : " + s.feedback().replaceAll("\\s+", " "));
    }

    // Sans clé réglée, personne n'entre.
    private boolean allowed(String login) {
        if (adminKey.isEmpty() || login == null || !login.startsWith("Basic ")) {
            return false;
        }
        try {
            String pair = new String(Base64.getDecoder().decode(login.substring(6).trim()), StandardCharsets.UTF_8);
            return MessageDigest.isEqual(pair.substring(pair.indexOf(':') + 1).getBytes(StandardCharsets.UTF_8),
                    adminKey.getBytes(StandardCharsets.UTF_8));
        } catch (IllegalArgumentException e) {
            return false;
        }
    }
}
