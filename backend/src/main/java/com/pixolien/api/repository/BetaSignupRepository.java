package com.pixolien.api.repository;

import com.pixolien.api.dto.Requests;
import java.time.OffsetDateTime;
import java.util.List;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class BetaSignupRepository {

    public record Signup(String pseudo, String email, String city, String console, boolean wantsIphone,
                         boolean wantsExchange, String feedback, OffsetDateTime createdAt) {
    }

    private final JdbcClient db;

    public BetaSignupRepository(JdbcClient db) {
        this.db = db;
    }

    public long count() {
        return db.sql("select count(*) from beta_signup").query(Long.class).single();
    }

    /** Un e-mail déjà inscrit garde sa première inscription : la réponse est alors faux. */
    public boolean add(Requests.BetaSignup form) {
        return db.sql("""
                insert into beta_signup (pseudo, email, city, console, wants_iphone, wants_exchange, feedback)
                values (?, ?, ?, ?, ?, ?, ?) on conflict do nothing
                """).params(form.pseudo().strip(), form.email().strip(), form.city(), form.console(),
                form.wantsIphone(), form.wantsExchange(), form.feedback().strip()).update() == 1;
    }

    public List<Signup> all() {
        return db.sql("""
                select pseudo, email, city, console, wants_iphone, wants_exchange, feedback, created_at
                from beta_signup order by id desc
                """).query(Signup.class).list();
    }
}
