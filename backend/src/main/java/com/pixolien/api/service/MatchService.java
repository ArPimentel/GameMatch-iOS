package com.pixolien.api.service;

import com.pixolien.api.dto.Requests;
import com.pixolien.api.dto.Views;
import com.pixolien.api.repository.MatchRepository;
import java.util.List;
import java.util.UUID;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class MatchService {

    private final MatchRepository matches;

    public MatchService(MatchRepository matches) {
        this.matches = matches;
    }

    /** Un match naît quand les deux gamers se sont likés. */
    @Transactional
    public Views.SwipeResult swipe(UUID me, Requests.Swipe form) {
        UUID other = form.gamerId();
        if (me.equals(other)) {
            throw ApiException.invalid("Tu ne peux pas te swiper toi-même.");
        }
        if (matches.lockPair(me, other) != 2 || matches.blockedBetween(me, other)) {
            throw ApiException.notFound();
        }
        matches.swipe(me, other, form.liked());
        if (!form.liked() || !matches.likes(other, me)) {
            return new Views.SwipeResult(false, null);
        }
        return new Views.SwipeResult(true, matches.createMatch(me, other));
    }

    public List<Views.Message> messages(UUID me, UUID match, long after) {
        requireTalk(match, me);
        return matches.messages(match, after);
    }

    public Views.Message send(UUID me, UUID match, String body) {
        requireTalk(match, me);
        return matches.addMessage(match, me, body.trim());
    }

    public void block(UUID me, UUID other) {
        if (me.equals(other)) {
            throw ApiException.invalid("Tu ne peux pas te bloquer toi-même.");
        }
        try {
            matches.block(me, other);
        } catch (DataIntegrityViolationException e) {
            throw ApiException.notFound();
        }
    }

    public void report(UUID me, Requests.Report form) {
        if ((form.gamerId() == null) == (form.listingId() == null)) {
            throw ApiException.invalid("Signale un gamer ou une annonce.");
        }
        try {
            matches.report(me, form);
        } catch (DataIntegrityViolationException e) {
            throw ApiException.notFound();
        }
    }

    private void requireTalk(UUID match, UUID me) {
        if (!matches.canTalk(match, me)) {
            throw ApiException.notFound();
        }
    }
}
