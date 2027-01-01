package com.pixolien.api.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class EmailCodeRepository {

    public enum Purpose { VERIFY, RESET }

    private final JdbcClient db;

    public EmailCodeRepository(JdbcClient db) {
        this.db = db;
    }

    /** Remplace le code, sauf si un autre est parti il y a moins d'une minute ou si 5 sont partis en 24 heures. */
    public boolean replace(UUID gamerId, Purpose purpose, String codeHash, Instant expiresAt) {
        return db.sql("""
                insert into email_code as c (gamer_id, purpose, code_hash, expires_at) values (?, ?, ?, ?)
                on conflict (gamer_id, purpose) do update
                set code_hash = excluded.code_hash, expires_at = excluded.expires_at, attempts = 0, sent_at = now(),
                    sends = case when c.first_sent_at < now() - interval '1 day' then 1 else c.sends + 1 end,
                    first_sent_at = case when c.first_sent_at < now() - interval '1 day' then now() else c.first_sent_at end
                where c.sent_at < now() - interval '1 minute'
                  and (c.sends < 5 or c.first_sent_at < now() - interval '1 day')
                """).params(gamerId, purpose.name(), codeHash, Timestamp.from(expiresAt)).update() == 1;
    }

    /** Compte l'essai avant de donner l'empreinte : 5 essais au plus, même envoyés en même temps. */
    public Optional<String> attempt(UUID gamerId, Purpose purpose) {
        return db.sql("""
                update email_code set attempts = attempts + 1
                where gamer_id = ? and purpose = ? and attempts < 5 and expires_at > now()
                returning code_hash
                """).params(gamerId, purpose.name()).query(String.class).optional();
    }

    /** Un code ne sert qu'une fois. La ligne reste, pour garder le compte des envois. */
    public boolean consume(UUID gamerId, Purpose purpose, String codeHash) {
        return db.sql("""
                update email_code set expires_at = now()
                where gamer_id = ? and purpose = ? and code_hash = ? and expires_at > now()
                """).params(gamerId, purpose.name(), codeHash).update() == 1;
    }
}
