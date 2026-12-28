import SwiftUI

struct AccueilView: View {
    @EnvironmentObject var store: GameMatchStore
    @State private var showSearch = false
    @State private var selectedGame: Game?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("Bibliothèque des jeux")
                    .font(.title2.bold())

                Button {
                    showSearch = true
                } label: {
                    HStack(spacing: 14) {
                        MegaDrivePad(width: 74)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Ton prochain jeu")
                                .font(.headline)
                            Text("Rechercher un jeu")
                                .font(.subheadline)
                                .foregroundColor(GMColor.cyan)
                        }
                        Spacer()
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(GMColor.cyan)
                    }
                    .padding(16)
                    .gmCard()
                }
                .buttonStyle(.plain)

                ForEach(OfferType.allCases) { type in
                    section(type)
                }
            }
            .padding(18)
        }
        .sheet(isPresented: $showSearch) {
            RechercheView(selectedGame: $selectedGame)
                .environmentObject(store)
        }
        .sheet(item: $selectedGame) { game in
            GameDetailView(game: game)
                .environmentObject(store)
        }
    }

    private func section(_ type: OfferType) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(type.rawValue)
                .font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(store.games.filter { $0.type == type }) { game in
                        GameCard(game: game)
                            .onTapGesture { selectedGame = game }
                    }
                }
            }
        }
    }
}

struct GameCard: View {
    @EnvironmentObject var store: GameMatchStore
    let game: Game

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 14)
                    .fill(LinearGradient(colors: [GMColor.violet.opacity(0.75), GMColor.cyan.opacity(0.55)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 150, height: 105)
                if game.title.contains("Mega Drive") {
                    MegaDrivePad(width: 118)
                        .frame(width: 150, height: 105)
                } else {
                    Text(game.emoji)
                        .font(.system(size: 52))
                        .frame(width: 150, height: 105)
                }
                Button {
                    store.toggleFavorite(game)
                } label: {
                    Image(systemName: store.favoriteIDs.contains(game.id) ? "heart.fill" : "heart")
                        .foregroundColor(store.favoriteIDs.contains(game.id) ? .pink : .white)
                        .padding(8)
                }
            }
            Text(game.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)
                .frame(width: 150, alignment: .leading)
            HStack {
                Text(game.platform)
                    .font(.caption)
                    .foregroundColor(GMColor.textSecondary)
                Spacer()
                Text(priceText)
                    .font(.subheadline.bold())
                    .foregroundColor(GMColor.cyan)
            }
            .frame(width: 150)
        }
        .padding(10)
        .gmCard()
    }

    private var priceText: String {
        switch game.type {
        case .vente: return "\(game.price) €"
        case .location: return "\(game.price) €/sem."
        case .echange: return "Échange"
        }
    }
}

struct RechercheView: View {
    @EnvironmentObject var store: GameMatchStore
    @Binding var selectedGame: Game?
    @Environment(\.dismiss) var dismiss
    @State private var query = ""
    @State private var typeFilter: OfferType?
    @State private var platformFilter = "Toutes"

    private var results: [Game] {
        store.games.filter { game in
            let matchesQuery = query.isEmpty || game.title.localizedCaseInsensitiveContains(query)
            let matchesType = typeFilter == nil || game.type == typeFilter
            let matchesPlatform = platformFilter == "Toutes" || game.platform == platformFilter
            return matchesQuery && matchesType && matchesPlatform
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GMColor.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(GMColor.textSecondary)
                            TextField("Rechercher un jeu", text: $query)
                                .autocapitalization(.none)
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 50)
                        .background(GMColor.surface)
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(GMColor.border))

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                Chip(title: "Tous", isSelected: typeFilter == nil) { typeFilter = nil }
                                ForEach(OfferType.allCases) { type in
                                    Chip(title: type.rawValue, isSelected: typeFilter == type) {
                                        typeFilter = type
                                    }
                                }
                                ForEach(["Toutes", "PS5", "Switch", "Xbox", "PS4", "Rétro"], id: \.self) { platform in
                                    Chip(title: platform, isSelected: platformFilter == platform) {
                                        platformFilter = platform
                                    }
                                }
                            }
                        }

                        if results.isEmpty {
                            Text("Aucun jeu trouvé.")
                                .foregroundColor(GMColor.textSecondary)
                                .padding(.top, 30)
                        }

                        ForEach(results) { game in
                            Button {
                                dismiss()
                                selectedGame = game
                            } label: {
                                HStack(spacing: 14) {
                                    if game.title.contains("Mega Drive") {
                                        MegaDrivePad(width: 72)
                                    } else {
                                        Text(game.emoji)
                                            .font(.system(size: 34))
                                            .frame(width: 72)
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(game.title).font(.headline)
                                        Text("\(game.platform) · \(game.type.rawValue) · \(game.city)")
                                            .font(.caption)
                                            .foregroundColor(GMColor.textSecondary)
                                    }
                                    Spacer()
                                    Text(game.type == .echange ? "Échange" : "\(game.price) €")
                                        .fontWeight(.bold)
                                        .foregroundColor(GMColor.cyan)
                                }
                                .padding(14)
                                .gmCard()
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Recherche")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct GameDetailView: View {
    @EnvironmentObject var store: GameMatchStore
    let game: Game
    @Environment(\.dismiss) var dismiss
    @State private var showPayment = false

    var body: some View {
        NavigationStack {
            ZStack {
                GMColor.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(LinearGradient(colors: [GMColor.violet.opacity(0.8), GMColor.cyan.opacity(0.55)],
                                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(height: 190)
                            if game.title.contains("Mega Drive") {
                                MegaDrivePad(width: 240)
                            } else {
                                Text(game.emoji).font(.system(size: 92))
                            }
                        }

                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(game.title).font(.title2.bold())
                                Text("\(game.platform) · \(game.type.rawValue) · \(game.city)")
                                    .foregroundColor(GMColor.textSecondary)
                            }
                            Spacer()
                            Button {
                                store.toggleFavorite(game)
                            } label: {
                                Image(systemName: store.favoriteIDs.contains(game.id) ? "heart.fill" : "heart")
                                    .font(.title2)
                                    .foregroundColor(store.favoriteIDs.contains(game.id) ? .pink : .white)
                            }
                        }

                        Text(game.detail)
                            .foregroundColor(GMColor.textSecondary)

                        HStack {
                            Text(game.seller).fontWeight(.semibold)
                            RatingLabel(rating: game.sellerRating)
                            Spacer()
                            Text(priceText)
                                .font(.title3.bold())
                                .foregroundColor(GMColor.cyan)
                        }
                        .padding(16)
                        .gmCard()

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Ta note pour ce jeu (modifiable)")
                                .font(.headline)
                            StarRating(rating: Binding(
                                get: { store.myGameRatings[game.id] ?? 0 },
                                set: { store.myGameRatings[game.id] = $0 }
                            ), size: 30)
                        }

                        GMPrimaryButton(title: paymentTitle, systemImage: "creditcard.fill") {
                            showPayment = true
                        }
                        Text("Paiement simulé : aucun débit réel.")
                            .font(.caption)
                            .foregroundColor(GMColor.textSecondary)
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Détail du jeu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
            .sheet(isPresented: $showPayment) {
                PaymentView(label: game.title, amount: paymentAmount)
                    .environmentObject(store)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var priceText: String {
        switch game.type {
        case .vente: return "\(game.price) €"
        case .location: return "\(game.price) €/sem. + caution \(game.caution) €"
        case .echange: return "Caution \(game.caution) €"
        }
    }

    private var paymentAmount: Int {
        game.type == .vente ? game.price : game.caution
    }

    private var paymentTitle: String {
        game.type == .vente ? "Payer \(game.price) €" : "Payer la caution \(game.caution) €"
    }
}
