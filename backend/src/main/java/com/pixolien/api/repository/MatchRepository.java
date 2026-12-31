package com.pixolien.api.repository;

import com.pixolien.api.dto.Requests;
import com.pixolien.api.dto.Views;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class MatchRepository {

    private static final String NOT_BLOCKED = """
             and not exists (select 1 from block b where (b.blocker_id = m.a_id and b.blocked_id = m.b_id)
                                                      or (b.blocker_id = m.b_id and b.blocked_id = m.a_id))
            """;

    private final JdbcClient db;

    public MatchRepository(JdbcClient db) {
        this.db = db;
    }

    /** Deux likes croisés au même instant passent ici l'un après l'autre. */
    public int lockPair(UUID one, UUID two) {
        return db.sql("select id from gamer where id in (?, ?) order by id for no key update").params(one, two)
                .query(UUID.class).list().size();
    }

    public boolean blockedBetween(UUID one, UUID two) {
        return db.sql("""
                select exists (select 1 from block where (blocker_id = :one and blocked_id = :two)
                                                      or (blocker_id = :two and blocked_id = :one))
                """).param("one", one).param("two", two).query(Boolean.class).single();
    }

    public void swipe(UUID from, UUID to, boolean liked) {
        db.sql("""
                insert into swipe (from_id, to_id, liked) values (?, ?, ?)
                on conflict (from_id, to_id) do update set liked = excluded.liked
                """).params(from, to, liked).update();
    }

    public boolean likes(UUID from, UUID to) {
        return db.sql("select exists (select 1 from swipe where from_id = ? and to_id = ? and liked)")
                .params(from, to).query(Boolean.class).single();
    }

    public UUID createMatch(UUID one, UUID two) {
        db.sql("""
                insert into game_match (a_id, b_id)
                values (least(:one, :two), greatest(:one, :two)) on conflict (a_id, b_id) do nothing
                """).param("one", one).param("two", two).update();
        return db.sql("select id from game_match where a_id = least(:one, :two) and b_id = greatest(:one, :two)")
                .param("one", one).param("two", two).query(UUID.class).single();
    }

    public List<Views.Match> matches(UUID me) {
        return db.sql("""
                select m.id, g.id as gamer_id, g.pseudo, g.console, g.city, last.body as last_message,
                       coalesce(last.created_at, m.created_at) as last_at
                from game_match m
                join gamer g on g.id = case when m.a_id = :me then m.b_id else m.a_id end
                left join lateral (select body, created_at from message where match_id = m.id
                                   order by id desc limit 1) last on true
                where (m.a_id = :me or m.b_id = :me)
                """ + NOT_BLOCKED + " order by last_at desc limit 200").param("me", me)
                .query(Views.Match.class).list();
    }

    /** Vrai si ce gamer fait partie du match et que personne n'a bloqué l'autre. */
    public boolean canTalk(UUID match, UUID me) {
        return db.sql("select exists (select 1 from game_match m where m.id = :match and (m.a_id = :me or m.b_id = :me)"
                + NOT_BLOCKED + ")").param("match", match).param("me", me).query(Boolean.class).single();
    }

    /** Sans curseur : les 100 derniers. Avec curseur : les suivants. Toujours du plus ancien au plus récent. */
    public List<Views.Message> messages(UUID match, long after) {
        String page = after > 0
                ? "select * from message where match_id = :match and id > :after order by id limit 100"
                : "select * from message where match_id = :match and id > :after order by id desc limit 100";
        return db.sql("select id, sender_id, body, created_at from (" + page + ") recent order by id")
                .param("match", match).param("after", after).query(Views.Message.class).list();
    }

    public Views.Message addMessage(UUID match, UUID sender, String body) {
        return db.sql("""
                insert into message (match_id, sender_id, body) values (?, ?, ?)
                returning id, sender_id, body, created_at
                """).params(match, sender, body).query(Views.Message.class).single();
    }

    public void block(UUID me, UUID other) {
        db.sql("insert into block (blocker_id, blocked_id) values (?, ?) on conflict do nothing")
                .params(me, other).update();
    }

    public Optional<Long> report(UUID me, Requests.Report form) {
        return db.sql("""
                insert into report (reporter_id, gamer_id, listing_id, reason) values (:me, :gamer, :listing, :reason)
                returning id
                """).param("me", me).param("gamer", form.gamerId(), java.sql.Types.OTHER)
                .param("listing", form.listingId(), java.sql.Types.OTHER).param("reason", form.reason().trim())
                .query(Long.class).optional();
    }
}
