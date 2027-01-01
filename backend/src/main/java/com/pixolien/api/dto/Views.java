package com.pixolien.api.dto;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

// Réponses envoyées à l'app. L'e-mail n'apparaît que dans Me.
public final class Views {

    private Views() {
    }

    public record Session(String token, Instant expiresAt, Me me) {
    }

    public record Me(UUID id, String pseudo, String email, String console, String city, String bio,
                     boolean emailVerified) {
    }

    public record Gamer(UUID id, String pseudo, String console, String city, String bio) {
    }

    public record Listing(UUID id, UUID ownerId, String ownerPseudo, String city, String kind, String title,
                          String productType, String condition, String console, Integer priceCents,
                          LocalDate rentalFrom, LocalDate rentalTo, String wanted, boolean hasPhoto,
                          Instant createdAt) {
    }

    public record SwipeResult(boolean matched, UUID matchId) {
    }

    public record Match(UUID id, UUID gamerId, String pseudo, String console, String city, String lastMessage,
                        Instant lastAt) {
    }

    public record Message(long id, UUID senderId, String body, Instant createdAt) {
    }
}
