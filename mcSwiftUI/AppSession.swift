// AppSession.swift — Pixolien
import SwiftUI

/// Qui utilise l'app : personne, un visiteur de la démo ou un gamer connecté.
@MainActor
final class AppSession: ObservableObject {
    @Published private(set) var me: Me?
    @Published var demo = false
    @Published private(set) var restoring = true

    func restore() async {
        defer { restoring = false }
        guard let token = TokenStore.read() else { return }
        PixolienAPI.shared.token = token
        do { me = try await PixolienAPI.shared.me() } catch let error as APIError where error.status == 401 { close() } catch {
            // Serveur injoignable : le jeton est gardé pour la prochaine ouverture.
            PixolienAPI.shared.token = nil
        }
    }
    func open(_ reply: SessionReply) {
        PixolienAPI.shared.token = reply.token
        TokenStore.save(reply.token)
        me = reply.me
    }
    func update(_ profile: Me) { me = profile }
    func logout() async { try? await PixolienAPI.shared.logout(); close() }
    func close() { PixolienAPI.shared.token = nil; TokenStore.save(nil); me = nil }

    /// Texte à afficher, ou nil si la demande a juste été annulée. Une session expirée ramène à la connexion.
    func explain(_ error: Error) -> String? {
        if error is CancellationError { return nil }
        if let refusal = error as? APIError, refusal.status == 401 { close() }
        return (error as? APIError)?.message ?? "Réponse inattendue du serveur."
    }
}

/// Liens discrets vers les réseaux, réglés dans CustomFonts-Info.plist. Rien ne s'affiche tant qu'ils sont vides.
struct SocialLinks: View {
    private var links: [(name: String, url: URL)] {
        [("Instagram", "PixolienInstagramURL"), ("Facebook", "PixolienFacebookURL")].compactMap { name, key in
            guard let text = Bundle.main.object(forInfoDictionaryKey: key) as? String, text.hasPrefix("https://"), let url = URL(string: text) else { return nil }
            return (name, url)
        }
    }
    var body: some View {
        if !links.isEmpty {
            HStack(spacing: GMSpacing.l) { ForEach(links, id: \.name) { Link($0.name, destination: $0.url).frame(minHeight: 44) } }
                .font(GMFont.secondary).foregroundColor(GMColor.textSecondary).frame(maxWidth: .infinity)
        }
    }
}
