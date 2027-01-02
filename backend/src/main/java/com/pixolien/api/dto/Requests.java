package com.pixolien.api.dto;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.util.UUID;

// Corps des requêtes envoyées par l'app.
public final class Requests {

    public static final String CONSOLES = "PS5|PS4|Xbox|Switch|PC|Rétro";

    private Requests() {
    }

    // BCrypt lit 72 octets au plus : 64 caractères simples suffisent.
    public record Register(
            @NotNull @Pattern(regexp = "[\\p{L}\\p{N}_.-]{3,30}", message = "3 à 30 lettres, chiffres, points ou tirets")
            String pseudo,
            @NotBlank @Email @Size(max = 254) String email,
            @NotNull @Size(min = 8, max = 64, message = "8 à 64 caractères") String password,
            @NotNull @Pattern(regexp = CONSOLES) String console,
            @NotBlank @Size(max = 80) String city,
            @AssertTrue(message = "la bêta est réservée aux adultes") boolean adult) {
    }

    // Formulaire bêta du site.
    public record BetaSignup(
            @NotBlank @Size(max = 40) String pseudo,
            @NotBlank @Email @Size(max = 254) String email,
            @NotBlank @Size(max = 40) String city,
            @NotBlank @Size(max = 40) String console,
            boolean wantsIphone,
            boolean wantsExchange,
            @NotNull @Size(max = 600) String feedback,
            @AssertTrue(message = "accord nécessaire pour te contacter") boolean consent) {
    }

    public record Login(@NotBlank @Size(max = 254) String email, @NotBlank @Size(max = 64) String password) {
    }

    public record Code(@NotNull @Pattern(regexp = "[0-9]{6}", message = "6 chiffres") String code) {
    }

    public record Forgot(@NotBlank @Size(max = 254) String email) {
    }

    public record Reset(
            @NotBlank @Size(max = 254) String email,
            @NotNull @Pattern(regexp = "[0-9]{6}", message = "6 chiffres") String code,
            @NotNull @Size(min = 8, max = 64, message = "8 à 64 caractères") String password) {
    }

    public record Profile(
            @NotNull @Pattern(regexp = CONSOLES) String console,
            @NotBlank @Size(max = 80) String city,
            @NotNull @Size(max = 500) String bio) {
    }

    public record DeleteAccount(@NotBlank @Size(max = 64) String password) {
    }

    public enum Kind { SALE, RENTAL, EXCHANGE }

    public record NewListing(
            @NotNull Kind kind,
            @NotBlank @Size(max = 100) String title,
            @NotBlank @Size(max = 30) String productType,
            @NotBlank @Size(max = 30) String condition,
            @NotNull @Pattern(regexp = CONSOLES) String console,
            @Min(0) @Max(500000) Integer priceCents,
            LocalDate rentalFrom,
            LocalDate rentalTo,
            @Size(max = 100) String wanted) {
    }

    public record Swipe(@NotNull UUID gamerId, @NotNull Boolean liked) {
    }

    public record NewMessage(@NotBlank @Size(max = 2000) String body) {
    }

    public record Report(UUID gamerId, UUID listingId, @NotBlank @Size(max = 500) String reason) {
    }
}
