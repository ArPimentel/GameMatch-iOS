package com.pixolien.api.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

/**
 * 10 mots de passe faux bloquent un compte 15 minutes. En mémoire : valable
 * pour un seul serveur, ce qui suffit à la bêta.
 */
@Component
public class LoginThrottle {

    private static final int MAX_FAILURES = 10;
    private static final Duration WINDOW = Duration.ofMinutes(15);
    private static final int MAX_KEYS = 10_000;

    private record Failures(int count, Instant since) {
    }

    private final Clock clock;
    private final Map<String, Failures> failures = new LinkedHashMap<>() {
        @Override
        protected boolean removeEldestEntry(Map.Entry<String, Failures> eldest) {
            return size() > MAX_KEYS;
        }
    };

    public LoginThrottle(Clock clock) {
        this.clock = clock;
    }

    public synchronized void check(String key) {
        Failures known = current(key);
        if (known != null && known.count() >= MAX_FAILURES) {
            throw new ApiException(HttpStatus.TOO_MANY_REQUESTS, "too-many-attempts",
                    "Trop d'essais. Réessaie dans 15 minutes.");
        }
    }

    public synchronized void failed(String key) {
        Failures known = current(key);
        failures.put(key, known == null ? new Failures(1, clock.instant())
                : new Failures(known.count() + 1, known.since()));
    }

    public synchronized void succeeded(String key) {
        failures.remove(key);
    }

    private Failures current(String key) {
        Failures known = failures.get(key);
        if (known != null && known.since().plus(WINDOW).isBefore(clock.instant())) {
            failures.remove(key);
            return null;
        }
        return known;
    }
}
