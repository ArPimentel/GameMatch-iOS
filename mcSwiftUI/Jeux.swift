import Foundation

// Modèles et données de démonstration de GameMatch.
// Tout reste en mémoire : inscription et paiement sont simulés.

enum OfferType: String, CaseIterable, Identifiable {
    case vente = "Vente"
    case location = "Location"
    case echange = "Échange"

    var id: String { rawValue }
}

struct Game: Identifiable {
    let id = UUID()
    var title: String
    var platform: String
    var type: OfferType
    var price: Int // euros ; 0 pour un échange
    var caution: Int // euros, pour location et échange
    var seller: String
    var sellerRating: Double
    var city: String
    var detail: String
    var emoji: String
}

struct Gamer: Identifiable {
    let id = UUID()
    var pseudo: String
    var city: String
    var rating: Double
    var gamesCount: Int
    var bio: String
    var emoji: String
    var distanceKm: Double = 2.0
    // Zone approximative seulement, jamais une adresse exacte.
    var latitude: Double = 50.6292
    var longitude: Double = 3.0573
}

struct ChatMessage: Identifiable {
    let id = UUID()
    var text: String
    var fromMe: Bool
}

struct Conversation: Identifiable {
    let id = UUID()
    var gamer: String
    var emoji: String
    var unread: Int
    var messages: [ChatMessage]
}

struct SavedCard: Identifiable {
    let id = UUID()
    var brand: String
    var last4: String // jamais le numéro complet
}

struct PaymentRecord: Identifiable {
    let id = UUID()
    var label: String
    var amount: Int
    var reference: String
}

struct ReportRecord: Identifiable {
    let id = UUID()
    var category: String
    var subject: String
    var detail: String
    var reference: String
    var date: Date
}

struct MatchTrace: Identifiable {
    let id = UUID()
    var gamer: String
    var meetingPoint: String
    var date: Date // trace privée horodatée, sécurité et litige
}

final class GameMatchStore: ObservableObject {
    @Published var isLoggedIn = false
    @Published var pseudo = "Arturo"
    @Published var games: [Game] = GameMatchStore.sampleGames
    @Published var gamers: [Gamer] = GameMatchStore.sampleGamers
    @Published var conversations: [Conversation] = GameMatchStore.sampleConversations
    @Published var favoriteIDs: Set<UUID> = []
    @Published var myGameRatings: [UUID: Int] = [:] // note modifiable, une par jeu
    @Published var myGamerRatings: [UUID: Int] = [:] // note modifiable, une par gamer
    @Published var savedCards: [SavedCard] = [SavedCard(brand: "Visa", last4: "4242")]
    @Published var payments: [PaymentRecord] = []
    @Published var ibanMasked = ""

    // Profil complet modifiable
    @Published var city = "Lille"
    @Published var bio = "Fan de jeux rétro et de nouveautés, échanges à Lille."
    @Published var favoritePlatform = "PS5"

    // Vie privée et confort visuel
    @Published var profileVisible = true
    @Published var cityOnly = true // jamais d'adresse exacte publique
    @Published var messagesFromMatchesOnly = true
    @Published var largeText = false
    @Published var reduceAnimations = false
    @Published var highContrast = false

    // Gestion des gamers
    @Published var favoriteGamerIDs: Set<UUID> = []
    @Published var blockedGamerIDs: Set<UUID> = []
    @Published var matchedGamerIDs: Set<UUID> = []
    @Published var passedGamerIDs: Set<UUID> = []
    @Published var reports: [ReportRecord] = []
    @Published var matchTraces: [MatchTrace] = []

    func toggleFavorite(_ game: Game) {
        if favoriteIDs.contains(game.id) {
            favoriteIDs.remove(game.id)
        } else {
            favoriteIDs.insert(game.id)
        }
    }

    func publish(title: String, platform: String, type: OfferType, price: Int) {
        let caution = type == .vente ? 0 : 200
        let game = Game(title: title, platform: platform, type: type,
                        price: type == .echange ? 0 : price, caution: caution,
                        seller: pseudo, sellerRating: 4.9, city: "Lille",
                        detail: "Annonce publiée depuis l'application.",
                        emoji: "🎮")
        games.insert(game, at: 0)
    }

    func addCard(number: String) {
        let digits = number.filter { $0.isNumber }
        guard digits.count >= 4 else { return }
        // Seuls les 4 derniers chiffres sont gardés, masqués à l'affichage.
        savedCards.append(SavedCard(brand: "Carte", last4: String(digits.suffix(4))))
    }

    func recordPayment(label: String, amount: Int) -> String {
        let reference = "GM-" + String(Int.random(in: 100000...999999))
        payments.insert(PaymentRecord(label: label, amount: amount, reference: reference), at: 0)
        return reference
    }

    func sendMessage(_ text: String, in conversationID: UUID) {
        guard let index = conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        conversations[index].messages.append(ChatMessage(text: text, fromMe: true))
        conversations[index].unread = 0
    }

    // Modifier son propre message
    func editMessage(_ messageID: UUID, newText: String, in conversationID: UUID) {
        guard let c = conversations.firstIndex(where: { $0.id == conversationID }),
              let m = conversations[c].messages.firstIndex(where: { $0.id == messageID }),
              conversations[c].messages[m].fromMe else { return }
        conversations[c].messages[m].text = newText
    }

    // Supprimer son propre message
    func deleteMessage(_ messageID: UUID, in conversationID: UUID) {
        guard let c = conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        conversations[c].messages.removeAll { $0.id == messageID && $0.fromMe }
    }

    // Effacer toute la conversation
    func clearConversation(_ conversationID: UUID) {
        guard let c = conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        conversations[c].messages = []
        conversations[c].unread = 0
    }

    // Supprimer la conversation
    func deleteConversation(_ conversationID: UUID) {
        conversations.removeAll { $0.id == conversationID }
    }

    func toggleFavoriteGamer(_ gamer: Gamer) {
        if favoriteGamerIDs.contains(gamer.id) {
            favoriteGamerIDs.remove(gamer.id)
        } else {
            favoriteGamerIDs.insert(gamer.id)
        }
    }

    func blockGamer(_ gamer: Gamer) {
        blockedGamerIDs.insert(gamer.id)
        favoriteGamerIDs.remove(gamer.id)
        conversations.removeAll { $0.gamer == gamer.pseudo }
    }

    func unblockGamer(_ gamer: Gamer) {
        blockedGamerIDs.remove(gamer.id)
    }

    // Swipe à droite : match si l'autre gamer valide aussi (simulé).
    func swipeRight(_ gamer: Gamer) -> Bool {
        let mutual = gamer.rating >= 4.8 // simulation de validation mutuelle
        if mutual {
            matchedGamerIDs.insert(gamer.id)
            matchTraces.insert(MatchTrace(gamer: gamer.pseudo,
                                          meetingPoint: "À choisir ensemble",
                                          date: Date()), at: 0)
            if !conversations.contains(where: { $0.gamer == gamer.pseudo }) {
                conversations.insert(
                    Conversation(gamer: gamer.pseudo, emoji: gamer.emoji, unread: 0,
                                 messages: [ChatMessage(text: "Match ! On échange un jeu ?", fromMe: false)]),
                    at: 0)
            }
        }
        return mutual
    }

    func swipeLeft(_ gamer: Gamer) {
        passedGamerIDs.insert(gamer.id)
    }

    @discardableResult
    func submitReport(category: String, subject: String, detail: String) -> String {
        let reference = "GM-SIG-" + String(Int.random(in: 100000...999999))
        reports.insert(ReportRecord(category: category, subject: subject,
                                    detail: detail, reference: reference, date: Date()), at: 0)
        return reference
    }

    func deleteAccount() {
        isLoggedIn = false
        favoriteIDs = []
        favoriteGamerIDs = []
        matchedGamerIDs = []
        conversations = []
        payments = []
        savedCards = []
        ibanMasked = ""
    }

    static let sampleGames: [Game] = [
        Game(title: "God of War Ragnarök", platform: "PS5", type: .vente, price: 45, caution: 0,
             seller: "Mika_Games", sellerRating: 5.0, city: "Lille",
             detail: "État neuf, boîte et disque impeccables.", emoji: "🪓"),
        Game(title: "Astro Bot", platform: "PS5", type: .vente, price: 35, caution: 0,
             seller: "PixelNina", sellerRating: 4.9, city: "Lille",
             detail: "Terminé une fois, comme neuf.", emoji: "🤖"),
        Game(title: "Zelda: Tears of the Kingdom", platform: "Switch", type: .location, price: 8, caution: 200,
             seller: "LinkDuNord", sellerRating: 4.8, city: "Roubaix",
             detail: "Location à la semaine, caution remboursée au retour.", emoji: "🗡️"),
        Game(title: "Mario Kart 8 Deluxe", platform: "Switch", type: .echange, price: 0, caution: 200,
             seller: "TurboLille", sellerRating: 4.7, city: "Lille",
             detail: "Échange contre un jeu Switch récent.", emoji: "🏎️"),
        Game(title: "Elden Ring", platform: "PS5", type: .vente, price: 30, caution: 0,
             seller: "SoulsFan59", sellerRating: 4.9, city: "Villeneuve-d'Ascq",
             detail: "Version française, très bon état.", emoji: "⚔️"),
        Game(title: "Manette Mega Drive", platform: "Rétro", type: .vente, price: 25, caution: 0,
             seller: "RetroArturo", sellerRating: 5.0, city: "Lille",
             detail: "Manette d'origine testée, câble en bon état.", emoji: "🕹️"),
        Game(title: "FIFA 24", platform: "PS4", type: .location, price: 5, caution: 200,
             seller: "GoalKeeper", sellerRating: 4.6, city: "Tourcoing",
             detail: "Location week-end possible.", emoji: "⚽"),
        Game(title: "Hogwarts Legacy", platform: "Xbox", type: .echange, price: 0, caution: 200,
             seller: "Wizard59", sellerRating: 4.8, city: "Lille",
             detail: "Échange contre RPG Xbox.", emoji: "🪄")
    ]

    static let sampleGamers: [Gamer] = [
        Gamer(pseudo: "Mika_Games", city: "Lille", rating: 5.0, gamesCount: 24,
              bio: "RPG et jeux d'aventure, échanges le week-end.", emoji: "🎧", distanceKm: 1.2, latitude: 50.632, longitude: 3.062),
        Gamer(pseudo: "PixelNina", city: "Lille", rating: 4.9, gamesCount: 18,
              bio: "Collection rétro et nouveautés PS5.", emoji: "🌸", distanceKm: 2.4, latitude: 50.624, longitude: 3.048),
        Gamer(pseudo: "LinkDuNord", city: "Roubaix", rating: 4.8, gamesCount: 31,
              bio: "Fan Nintendo depuis toujours.", emoji: "🧢", distanceKm: 9.8, latitude: 50.694, longitude: 3.174),
        Gamer(pseudo: "TurboLille", city: "Lille", rating: 4.7, gamesCount: 12,
              bio: "Courses et jeux de sport.", emoji: "🏁", distanceKm: 3.1, latitude: 50.638, longitude: 3.075),
        Gamer(pseudo: "SoulsFan59", city: "Villeneuve-d'Ascq", rating: 4.9, gamesCount: 20,
              bio: "Souls-like, entraide et échanges.", emoji: "🔥", distanceKm: 6.5, latitude: 50.622, longitude: 3.144)
    ]

    static let sampleConversations: [Conversation] = [
        Conversation(gamer: "Mika_Games", emoji: "🎧", unread: 2, messages: [
            ChatMessage(text: "Salut ! God of War est toujours dispo ?", fromMe: false),
            ChatMessage(text: "Oui, on peut se voir à Lille centre.", fromMe: true),
            ChatMessage(text: "Parfait, samedi ça te va ?", fromMe: false)
        ]),
        Conversation(gamer: "PixelNina", emoji: "🌸", unread: 1, messages: [
            ChatMessage(text: "Astro Bot contre Elden Ring, ça te dit ?", fromMe: false)
        ]),
        Conversation(gamer: "LinkDuNord", emoji: "🧢", unread: 0, messages: [
            ChatMessage(text: "Merci pour la location, jeu rendu nickel !", fromMe: false)
        ])
    ]
}
