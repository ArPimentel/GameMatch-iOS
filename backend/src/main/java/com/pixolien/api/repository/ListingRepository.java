package com.pixolien.api.repository;

import com.pixolien.api.dto.Requests;
import com.pixolien.api.dto.Views;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class ListingRepository {

    private static final String SELECT = """
            select l.id, l.owner_id, g.pseudo as owner_pseudo, g.city, l.kind, l.title, l.product_type,
                   l.condition, l.console, l.price_cents, l.rental_from, l.rental_to, l.wanted,
                   l.photo is not null as has_photo, l.created_at
            from listing l join gamer g on g.id = l.owner_id
            """;

    private final JdbcClient db;

    public ListingRepository(JdbcClient db) {
        this.db = db;
    }

    public UUID insert(UUID owner, Requests.NewListing form) {
        return db.sql("""
                insert into listing (owner_id, kind, title, product_type, condition, console, price_cents,
                                     rental_from, rental_to, wanted)
                values (:owner, :kind, :title, :type, :condition, :console, :price, :from, :to, :wanted)
                returning id
                """)
                .param("owner", owner).param("kind", form.kind().name()).param("title", form.title().trim())
                .param("type", form.productType()).param("condition", form.condition())
                .param("console", form.console())
                .param("price", form.priceCents(), java.sql.Types.INTEGER)
                .param("from", form.rentalFrom(), java.sql.Types.DATE)
                .param("to", form.rentalTo(), java.sql.Types.DATE)
                .param("wanted", form.wanted(), java.sql.Types.VARCHAR)
                .query(UUID.class).single();
    }

    public Optional<Views.Listing> find(UUID id) {
        return db.sql(SELECT + " where l.id = ?").param(id).query(Views.Listing.class).optional();
    }

    /** Filtre vide = tout. Les caractères % et _ tapés par l'utilisateur sont cherchés tels quels. */
    public List<Views.Listing> search(UUID me, String kind, String console, String text, int page) {
        String pattern = "%" + text.trim().toLowerCase().replaceAll("([\\\\%_])", "\\\\$1") + "%";
        return db.sql(SELECT + """
                 where (:kind = '' or l.kind = :kind)
                   and (:console = '' or l.console = :console)
                   and lower(l.title) like :pattern
                   and not exists (select 1 from block b where (b.blocker_id = :me and b.blocked_id = g.id)
                                                            or (b.blocker_id = g.id and b.blocked_id = :me))
                 order by l.created_at desc, l.id limit 30 offset :offset
                """).param("kind", kind).param("console", console).param("pattern", pattern).param("me", me)
                .param("offset", page * 30).query(Views.Listing.class).list();
    }

    public List<Views.Listing> byOwner(UUID owner) {
        return db.sql(SELECT + " where l.owner_id = ? order by l.created_at desc limit 200").param(owner)
                .query(Views.Listing.class).list();
    }

    public boolean delete(UUID owner, UUID id) {
        return db.sql("delete from listing where id = ? and owner_id = ?").params(id, owner).update() == 1;
    }

    public boolean savePhoto(UUID owner, UUID id, byte[] jpeg) {
        return db.sql("update listing set photo = ? where id = ? and owner_id = ?").params(jpeg, id, owner)
                .update() == 1;
    }

    public Optional<byte[]> photo(UUID id) {
        return db.sql("select photo from listing where id = ? and photo is not null").param(id)
                .query((row, n) -> row.getBytes(1)).optional();
    }
}
