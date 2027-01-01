package com.pixolien.api.repository;

import com.pixolien.api.dto.Requests;
import com.pixolien.api.dto.Views;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class GamerRepository {

    public record Credentials(UUID id, String passwordHash) {
    }

    public record Identity(UUID id, boolean verified) {
    }

    private final JdbcClient db;

    public GamerRepository(JdbcClient db) {
        this.db = db;
    }

    public UUID insert(Requests.Register form, String email, String passwordHash) {
        return db.sql("""
                insert into gamer (pseudo, email, password_hash, console, city)
                values (?, ?, ?, ?, ?) returning id
                """).params(form.pseudo(), email, passwordHash, form.console(), form.city().trim())
                .query(UUID.class).single();
    }

    public Optional<Credentials> credentialsByEmail(String email) {
        return db.sql("select id, password_hash from gamer where lower(email) = ?").param(email)
                .query(Credentials.class).optional();
    }

    public Optional<Credentials> credentialsById(UUID id) {
        return db.sql("select id, password_hash from gamer where id = ?").param(id)
                .query(Credentials.class).optional();
    }

    public Views.Me me(UUID id) {
        return db.sql("select id, pseudo, email, console, city, bio, email_verified from gamer where id = ?").param(id)
                .query(Views.Me.class).single();
    }

    public void update(UUID id, Requests.Profile form) {
        db.sql("update gamer set console = ?, city = ?, bio = ? where id = ?")
                .params(form.console(), form.city().trim(), form.bio().trim(), id).update();
    }

    /** Efface aussi annonces, matchs et messages (on delete cascade). */
    public void delete(UUID id) {
        db.sql("delete from gamer where id = ?").param(id).update();
    }

    public void saveToken(String hash, UUID gamerId, Instant expiresAt) {
        db.sql("delete from session_token where gamer_id = ? and expires_at < now()").param(gamerId).update();
        db.sql("insert into session_token (token_hash, gamer_id, expires_at) values (?, ?, ?)")
                .params(hash, gamerId, Timestamp.from(expiresAt)).update();
    }

    public Optional<Identity> gamerByToken(String hash) {
        return db.sql("""
                select g.id, g.email_verified as verified
                from session_token t join gamer g on g.id = t.gamer_id
                where t.token_hash = ? and t.expires_at > now()
                """).param(hash).query(Identity.class).optional();
    }

    public void markVerified(UUID id) {
        db.sql("update gamer set email_verified = true where id = ?").param(id).update();
    }

    /** Le code reçu prouve aussi l'adresse. Tous les appareils sont déconnectés. */
    public void changePassword(UUID id, String passwordHash) {
        db.sql("update gamer set password_hash = ?, email_verified = true where id = ?")
                .params(passwordHash, id).update();
        db.sql("delete from session_token where gamer_id = ?").param(id).update();
    }

    public void deleteToken(String hash) {
        db.sql("delete from session_token where token_hash = ?").param(hash).update();
    }

    /** Gamers jamais swipés, même ville d'abord, sans les personnes bloquées. */
    public List<Views.Gamer> suggestions(UUID me) {
        return db.sql("""
                select g.id, g.pseudo, g.console, g.city, g.bio
                from gamer g join gamer m on m.id = :me
                where g.id <> :me
                  and not exists (select 1 from swipe s where s.from_id = :me and s.to_id = g.id)
                  and not exists (select 1 from block b where (b.blocker_id = :me and b.blocked_id = g.id)
                                                           or (b.blocker_id = g.id and b.blocked_id = :me))
                order by (lower(g.city) = lower(m.city)) desc, (g.console = m.console) desc, g.created_at desc
                limit 30
                """).param("me", me).query(Views.Gamer.class).list();
    }
}
