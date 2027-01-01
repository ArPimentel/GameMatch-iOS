// API.swift — Pixolien
// Tout ce qui parle au serveur : adresse, modèles, requêtes et jeton.
import Foundation
import Security

struct Gamer: Codable, Identifiable { let id: UUID; let pseudo, console, city, bio: String }

struct Me: Codable { let id: UUID; let pseudo, email, console, city, bio: String; let emailVerified: Bool? }

struct SessionReply: Codable { let token: String; let me: Me }

enum ListingKind: String, Codable, CaseIterable, Identifiable {
    case sale = "SALE", rental = "RENTAL", exchange = "EXCHANGE"
    var id: String { rawValue }
    var label: String { switch self { case .sale: return "Vente"; case .rental: return "Location"; case .exchange: return "Échange" } }
}

struct Listing: Codable, Identifiable {
    let id, ownerId: UUID
    let ownerPseudo, city: String
    let kind: ListingKind
    let title, productType, condition, console: String
    let priceCents: Int?
    let rentalFrom, rentalTo, wanted: String?
    let hasPhoto: Bool
    var priceLabel: String {
        guard let priceCents else { return "Échange" }
        return (Double(priceCents) / 100).formatted(.currency(code: "EUR").locale(Locale(identifier: "fr_FR")))
    }
}

struct NewListing: Codable {
    var kind: ListingKind; var title, productType, condition, console: String
    var priceCents: Int?; var rentalFrom, rentalTo, wanted: String?
}

struct SwipeReply: Codable { let matched: Bool; let matchId: UUID? }

struct GamerMatch: Codable, Identifiable { let id, gamerId: UUID; let pseudo, console, city: String; let lastMessage: String? }

struct APIMessage: Codable, Identifiable { let id: Int; let senderId: UUID; let body: String }

struct APIError: LocalizedError {
    let status: Int; let message: String
    var errorDescription: String? { message }
}

let pixolienConsoles = ["PS5", "PS4", "Xbox", "Switch", "PC", "Rétro"]

final class PixolienAPI {
    static let shared = PixolienAPI()

    /// Adresse du serveur : clé PixolienAPIURL du fichier CustomFonts-Info.plist.
    let baseURL: URL
    var token: String?

    private init() {
        let address = Bundle.main.object(forInfoDictionaryKey: "PixolienAPIURL") as? String ?? ""
        baseURL = URL(string: address) ?? URL(string: "http://localhost:3000")!
    }

    private struct Empty: Codable {}
    private struct Refusal: Codable { let message: String }

    // MARK: Compte
    func register(pseudo: String, email: String, password: String, console: String, city: String) async throws -> SessionReply {
        struct Form: Encodable { let pseudo, email, password, console, city: String; let adult: Bool }
        return try await send("POST", "auth/register", Form(pseudo: pseudo, email: email, password: password, console: console, city: city, adult: true))
    }
    func login(email: String, password: String) async throws -> SessionReply { try await send("POST", "auth/login", ["email": email, "password": password]) }
    func verifyEmail(code: String) async throws -> Me { try await send("POST", "auth/verify", ["code": code]) }
    func resendCode() async throws { try await run("POST", "auth/verify/resend") }
    func forgotPassword(email: String) async throws { try await run("POST", "auth/forgot", ["email": email]) }
    func resetPassword(email: String, code: String, password: String) async throws -> SessionReply {
        try await send("POST", "auth/reset", ["email": email, "code": code, "password": password])
    }
    func logout() async throws { try await run("POST", "auth/logout") }
    func me() async throws -> Me { try await get("me") }
    func updateProfile(console: String, city: String, bio: String) async throws -> Me { try await send("PUT", "me", ["console": console, "city": city, "bio": bio]) }
    func deleteAccount(password: String) async throws { try await run("POST", "me/delete", ["password": password]) }

    // MARK: Annonces
    func listings(kind: ListingKind?, console: String, text: String) async throws -> [Listing] {
        try await get("listings", [URLQueryItem(name: "kind", value: kind?.rawValue ?? ""), URLQueryItem(name: "console", value: console), URLQueryItem(name: "q", value: text)])
    }
    func myListings() async throws -> [Listing] { try await get("listings/mine") }
    func publish(_ listing: NewListing) async throws -> Listing { try await send("POST", "listings", listing) }
    func deleteListing(_ id: UUID) async throws { try await run("DELETE", "listings/\(id)") }
    func photoURL(_ id: UUID) -> URL { baseURL.appendingPathComponent("listings/\(id)/photo") }
    func uploadPhoto(_ jpeg: Data, to id: UUID) async throws {
        let boundary = "pixolien-\(UUID().uuidString)"
        var body = Data("--\(boundary)\r\nContent-Disposition: form-data; name=\"photo\"; filename=\"photo.jpg\"\r\nContent-Type: image/jpeg\r\n\r\n".utf8)
        body.append(jpeg)
        body.append(Data("\r\n--\(boundary)--\r\n".utf8))
        _ = try await perform("POST", "listings/\(id)/photo", body: body, contentType: "multipart/form-data; boundary=\(boundary)")
    }

    // MARK: Matchs et messages
    func suggestions() async throws -> [Gamer] { try await get("gamers/suggestions") }
    func swipe(_ gamer: UUID, liked: Bool) async throws -> SwipeReply {
        struct Form: Encodable { let gamerId: UUID; let liked: Bool }
        return try await send("POST", "swipes", Form(gamerId: gamer, liked: liked))
    }
    func matches() async throws -> [GamerMatch] { try await get("matches") }
    func messages(_ match: UUID, after: Int) async throws -> [APIMessage] { try await get("matches/\(match)/messages", [URLQueryItem(name: "after", value: String(after))]) }
    func sendMessage(_ text: String, to match: UUID) async throws -> APIMessage { try await send("POST", "matches/\(match)/messages", ["body": text]) }
    func block(_ gamer: UUID) async throws { try await run("POST", "gamers/\(gamer)/block") }
    func report(gamer: UUID? = nil, listing: UUID? = nil, reason: String) async throws {
        struct Form: Encodable { let gamerId, listingId: UUID?; let reason: String }
        try await run("POST", "reports", Form(gamerId: gamer, listingId: listing, reason: reason))
    }

    // MARK: Transport
    private func get<Reply: Decodable>(_ path: String, _ query: [URLQueryItem] = []) async throws -> Reply {
        try JSONDecoder().decode(Reply.self, from: await perform("GET", path, query: query))
    }
    private func send<Reply: Decodable>(_ method: String, _ path: String, _ form: some Encodable) async throws -> Reply {
        try JSONDecoder().decode(Reply.self, from: await perform(method, path, body: JSONEncoder().encode(form)))
    }
    private func run(_ method: String, _ path: String) async throws { _ = try await perform(method, path) }
    private func run(_ method: String, _ path: String, _ form: some Encodable) async throws { _ = try await perform(method, path, body: JSONEncoder().encode(form)) }

    private func perform(_ method: String, _ path: String, query: [URLQueryItem] = [], body: Data? = nil, contentType: String = "application/json") async throws -> Data {
        var parts = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        if !query.isEmpty {
            parts.queryItems = query
            // « + » voudrait dire « espace » pour le serveur.
            parts.percentEncodedQuery = parts.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        }
        // Le serveur gratuit de Render s'endort : son réveil peut prendre une minute.
        var request = URLRequest(url: parts.url!, timeoutInterval: 90)
        request.httpMethod = method
        request.httpBody = body
        if body != nil { request.setValue(contentType, forHTTPHeaderField: "Content-Type") }
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        let data: Data, response: URLResponse
        do { (data, response) = try await URLSession.shared.data(for: request) } catch let error as URLError {
            if error.code == .cancelled { throw CancellationError() }
            throw APIError(status: 0, message: "Le serveur ne répond pas. Vérifie ta connexion.")
        }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            throw APIError(status: status, message: (try? JSONDecoder().decode(Refusal.self, from: data))?.message ?? "Une erreur est survenue. Réessaie.")
        }
        return data
    }
}

/// Le jeton de connexion reste dans le trousseau de l'iPhone.
enum TokenStore {
    private static let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "pixolien.session"]
    static func read() -> String? {
        var item: CFTypeRef?
        let search = query.merging([kSecReturnData as String: true]) { $1 }
        guard SecItemCopyMatching(search as CFDictionary, &item) == errSecSuccess, let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
    static func save(_ token: String?) {
        SecItemDelete(query as CFDictionary)
        guard let token else { return }
        let entry = query.merging([kSecValueData as String: Data(token.utf8), kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly]) { $1 }
        SecItemAdd(entry as CFDictionary, nil)
    }
}
