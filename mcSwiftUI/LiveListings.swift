// LiveListings.swift — Pixolien : annonces réelles, venues du serveur.
import PhotosUI
import SwiftUI

struct ListingCard: View {
    let listing: Listing
    var body: some View {
        VStack(alignment: .leading, spacing: GMSpacing.s) {
            ZStack(alignment: .bottomLeading) {
                Color.clear.frame(height: 120).overlay {
                    if listing.hasPhoto {
                        AsyncImage(url: PixolienAPI.shared.photoURL(listing.id)) { $0.resizable().scaledToFill() } placeholder: { GMColor.actionSoft }
                    } else {
                        GMColor.actionSoft.overlay(Image(systemName: "gamecontroller.fill").font(.largeTitle).foregroundColor(GMColor.action))
                    }
                }.clipped()
                GMPriceBadge(price: listing.priceLabel).padding(GMSpacing.s)
            }
            VStack(alignment: .leading, spacing: GMSpacing.xs) {
                Text(listing.title).font(GMFont.body.weight(.semibold)).foregroundColor(GMColor.textPrimary).lineLimit(1)
                Text("\(listing.console) · \(listing.condition)").font(GMFont.secondary).foregroundColor(GMColor.textSecondary).lineLimit(1)
                Text("\(listing.kind.label) · \(listing.city)").font(GMFont.minimum).foregroundColor(GMColor.textSecondary).lineLimit(1)
            }.padding([.horizontal, .bottom], GMSpacing.m)
        }.gmCard()
    }
}

struct LiveListings: View {
    @EnvironmentObject private var session: AppSession
    @State private var kind: ListingKind?
    @State private var console = ""
    @State private var text = ""
    @State private var listings: [Listing] = []
    @State private var loaded = false
    @State private var error: String?
    @State private var publishing = false
    @State private var refresh = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: GMSpacing.m) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            chip("Tout", kind == nil) { kind = nil }
                            ForEach(ListingKind.allCases) { item in chip(item.label, kind == item) { kind = item } }
                        }
                    }
                    Picker("Console", selection: $console) { Text("Toutes les consoles").tag(""); ForEach(pixolienConsoles, id: \.self) { Text($0).tag($0) } }
                    if let error { Text(error).foregroundColor(GMColor.favorite) }
                    if loaded && listings.isEmpty && error == nil {
                        Text("Aucune annonce pour l'instant. Publie la première !").foregroundColor(GMColor.textSecondary)
                    }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        ForEach(listings) { listing in NavigationLink { ListingDetail(listing: listing) { refresh += 1 } } label: { ListingCard(listing: listing) }.buttonStyle(.plain) }
                    }
                    GMPrimaryButton(title: "Publier un jeu", systemImage: "plus.circle.fill") { publishing = true }
                }.padding(GMSpacing.m)
            }
            .background(GMColor.background.ignoresSafeArea())
            .navigationTitle("Pixolien").navigationBarTitleDisplayMode(.inline)
            .searchable(text: $text, prompt: "Nom du jeu")
            .refreshable { await load() }
            .task(id: "\(kind?.rawValue ?? "")|\(console)|\(text)|\(refresh)") {
                try? await Task.sleep(nanoseconds: 300_000_000)
                if !Task.isCancelled { await load() }
            }
            .sheet(isPresented: $publishing) { PublishListing { refresh += 1 } }
        }
    }
    private func chip(_ title: String, _ selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) { GMChip(title: title, isSelected: selected) }.buttonStyle(.plain)
    }
    private func load() async {
        do { listings = try await PixolienAPI.shared.listings(kind: kind, console: console, text: text); error = nil; loaded = true } catch { self.error = session.explain(error) ?? self.error }
    }
}

struct ListingDetail: View {
    @EnvironmentObject private var session: AppSession
    @Environment(\.dismiss) private var dismiss
    let listing: Listing
    let changed: () -> Void
    @State private var note: String?
    @State private var liked = false
    @State private var reporting = false
    private var mine: Bool { listing.ownerId == session.me?.id }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: GMSpacing.m) {
                ListingCard(listing: listing)
                Text("Proposé par \(listing.ownerPseudo)").foregroundColor(GMColor.textPrimary)
                if let from = listing.rentalFrom, let to = listing.rentalTo { Text("Disponible du \(from) au \(to)").foregroundColor(GMColor.textSecondary) }
                if let wanted = listing.wanted, !wanted.isEmpty { Text("Recherche : \(wanted)").foregroundColor(GMColor.textSecondary) }
                if let note { Text(note).foregroundColor(GMColor.textPrimary) }
                if mine {
                    GMPrimaryButton(title: "Supprimer l'annonce", systemImage: "trash") {
                        run { try await PixolienAPI.shared.deleteListing(listing.id); changed(); dismiss() }
                    }
                } else {
                    GMPrimaryButton(title: "Ça m'intéresse", systemImage: "heart.fill") {
                        run {
                            let reply = try await PixolienAPI.shared.swipe(listing.ownerId, liked: true)
                            liked = true
                            note = reply.matched ? "C'est un match ! Retrouve \(listing.ownerPseudo) dans Messages." : "C'est noté. Vous pourrez discuter si \(listing.ownerPseudo) te like aussi."
                        }
                    }.disabled(liked)
                    Button("Signaler l'annonce", role: .destructive) { reporting = true }
                }
            }.padding(GMSpacing.m)
        }
        .background(GMColor.background.ignoresSafeArea()).navigationTitle(listing.title)
        .confirmationDialog("Pourquoi signaler cette annonce ?", isPresented: $reporting, titleVisibility: .visible) {
            ForEach(["Arnaque", "Contenu interdit", "Autre problème"], id: \.self) { reason in
                Button(reason) { run { try await PixolienAPI.shared.report(listing: listing.id, reason: reason); note = "Merci, le signalement est envoyé." } }
            }
        }
    }
    private func run(_ work: @escaping () async throws -> Void) { Task { do { try await work() } catch { note = session.explain(error) } } }
}

struct PublishListing: View {
    @EnvironmentObject private var session: AppSession
    @Environment(\.dismiss) private var dismiss
    let done: () -> Void
    @State private var kind = ListingKind.sale
    @State private var title = ""
    @State private var type = typeProduit[1]
    @State private var condition = etatDeProduit[1]
    @State private var console = pixolienConsoles[0]
    @State private var price = ""
    @State private var from = Date()
    @State private var to = Date()
    @State private var wanted = ""
    @State private var picked: PhotosPickerItem?
    @State private var photo: UIImage?
    @State private var created: Listing?
    @State private var busy = false
    @State private var error: String?

    private var cents: Int? {
        guard let value = Double(price.replacingOccurrences(of: ",", with: ".")), (0...5000).contains(value) else { return nil }
        return Int((value * 100).rounded())
    }
    private var ready: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty && (kind == .exchange || cents != nil) && !busy }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Annonce", selection: $kind) { ForEach(ListingKind.allCases) { Text($0.label).tag($0) } }.pickerStyle(.segmented)
                TextField("Nom du produit", text: $title)
                Picker("Type de produit", selection: $type) { ForEach(typeProduit, id: \.self) { Text($0) } }
                Picker("Console", selection: $console) { ForEach(pixolienConsoles, id: \.self) { Text($0) } }
                Picker("État", selection: $condition) { ForEach(etatDeProduit, id: \.self) { Text($0) } }
                if kind == .exchange { TextField("Jeu recherché en échange", text: $wanted) } else { TextField("Prix en euros", text: $price).keyboardType(.decimalPad) }
                if kind == .rental {
                    DatePicker("Début", selection: $from, displayedComponents: .date)
                    DatePicker("Fin", selection: $to, in: from..., displayedComponents: .date)
                }
                PhotosPicker(selection: $picked, matching: .images) { Label(photo == nil ? "Ajouter une photo" : "Changer la photo", systemImage: "camera.fill") }
                if let photo { Image(uiImage: photo).resizable().scaledToFit().frame(maxHeight: 200) }
                if let error { Text(error).foregroundColor(GMColor.favorite) }
                Button(busy ? "Publication…" : "Publier l'annonce") { Task { await publish() } }.disabled(!ready)
            }
            .navigationTitle("Publier un jeu")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
            .onChange(of: from) { value in if to < value { to = value } }
            .task(id: picked) {
                guard let picked else { return }
                if let data = try? await picked.loadTransferable(type: Data.self), let image = UIImage(data: data) { photo = image } else { error = "Cette photo n'est pas lisible." }
            }
        }
    }
    private func publish() async {
        busy = true; error = nil
        defer { busy = false }
        do {
            // Si seule la photo échoue, un nouvel essai ne publie pas l'annonce en double.
            if created == nil {
                created = try await PixolienAPI.shared.publish(NewListing(kind: kind, title: title, productType: type, condition: condition, console: console,
                    priceCents: kind == .exchange ? nil : cents, rentalFrom: kind == .rental ? day(from) : nil, rentalTo: kind == .rental ? day(to) : nil, wanted: kind == .exchange ? wanted : nil))
            }
            if let created, let jpeg = photo?.resizedJPEG() { try await PixolienAPI.shared.uploadPhoto(jpeg, to: created.id) }
            done(); dismiss()
        } catch { self.error = session.explain(error) }
    }
    private func day(_ date: Date) -> String {
        let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
    }
}

extension UIImage {
    /// Les photos HEIC de l'iPhone deviennent un JPEG léger, bien orienté.
    func resizedJPEG(maxSide: CGFloat = 1600) -> Data? {
        let scale = min(1, maxSide / max(size.width, size.height))
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat(); format.scale = 1
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in draw(in: CGRect(origin: .zero, size: target)) }.jpegData(compressionQuality: 0.8)
    }
}
