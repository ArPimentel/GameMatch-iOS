package com.pixolien.api.service;

import com.pixolien.api.dto.Requests;
import com.pixolien.api.dto.Requests.Kind;
import com.pixolien.api.dto.Views;
import com.pixolien.api.repository.ListingRepository;
import java.util.UUID;
import org.springframework.stereotype.Service;

@Service
public class ListingService {

    private final ListingRepository listings;

    public ListingService(ListingRepository listings) {
        this.listings = listings;
    }

    public Views.Listing create(UUID me, Requests.NewListing form) {
        if (form.kind() != Kind.EXCHANGE && form.priceCents() == null) {
            throw ApiException.invalid("Indique un prix.");
        }
        if (form.kind() == Kind.RENTAL && (form.rentalFrom() == null || form.rentalTo() == null
                || form.rentalTo().isBefore(form.rentalFrom()))) {
            throw ApiException.invalid("La date de fin doit suivre la date de début.");
        }
        return listings.find(listings.insert(me, form)).orElseThrow(ApiException::notFound);
    }

    public void savePhoto(UUID me, UUID id, byte[] upload) {
        if (!listings.savePhoto(me, id, Photos.clean(upload))) {
            throw ApiException.notFound();
        }
    }

    public void delete(UUID me, UUID id) {
        if (!listings.delete(me, id)) {
            throw ApiException.notFound();
        }
    }
}
