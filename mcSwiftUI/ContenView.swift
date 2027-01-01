// ContenView.swift — Pixolien
import SwiftUI

struct ContentView: View {
    @StateObject var viewRouter: ViewRouter
    @StateObject private var session = AppSession()
    var body: some View {
        Group {
            if session.restoring { ProgressView() } else if let me = session.me { if me.emailVerified == false { ConfirmerEmail(email: me.email) } else { LiveTabs() } } else if session.demo { demo } else { Inscription() }
        }
        .environmentObject(session)
        .task { await session.restore() }
    }
    /// Écrans d'exemple, sans compte ni serveur.
    private var demo: some View {
        VStack(spacing: 0) {
            HStack { Text("Démo : profils et annonces d'exemple").font(GMFont.minimum); Spacer(); Button("Quitter") { session.demo = false }.font(GMFont.secondary.weight(.semibold)) }
                .padding(.horizontal, 16).padding(.vertical, 8).background(GMColor.actionSoft)
            TabView(selection: $viewRouter.currentPage) { Accueil().tabItem { Label("Accueil", systemImage: "house.fill") }.tag(Page.home); Recherche().tabItem { Label("Recherche", systemImage: "magnifyingglass") }.tag(Page.liked); ProfilsMatch(profileImageName: "yahiko", name: "@Yahiko_Pain", bio: "Joueur passionné, échange et location.", city: "Paris", age: 26, yourGames: ["Zelda"], favoriteGames: ["Zelda"], favoriteProfiles: []).tabItem { Label("Matchs", systemImage: "heart.fill") }.tag(Page.profils); ViewMessage().tabItem { Label("Messages", systemImage: "message.fill") }.tag(Page.records); Profil(profileImageName: "jean_bon", name: "@Jean_Bon", bio: "Joueur à Marseille.", city: "Marseille", age: 30, yourGames: ["Mario Kart"], favoriteGames: ["Mario Kart"], favoriteProfiles: []).tabItem { Label("Profil", systemImage: "person.crop.circle.fill") }.tag(Page.user) }.tint(GMColor.action)
        }
    }
}

/// Les onglets d'un gamer connecté.
struct LiveTabs: View {
    var body: some View {
        TabView {
            LiveListings().tabItem { Label("Annonces", systemImage: "house.fill") }
            LiveSwipe().tabItem { Label("Gamers", systemImage: "heart.fill") }
            LiveMatches().tabItem { Label("Messages", systemImage: "message.fill") }
            LiveProfile().tabItem { Label("Profil", systemImage: "person.crop.circle.fill") }
        }.tint(GMColor.action)
    }
}
struct TopBar: View { var body: some View { HStack { Text("Pixolien").font(.headline).foregroundStyle(GMColor.brandSlate); Spacer(); GMChip(title: "Lille", isSelected: true) }.padding(.horizontal, 16).padding(.vertical, 10).background(GMColor.surface) } }
struct ContentView_Previews: PreviewProvider { static var previews: some View { ContentView(viewRouter: ViewRouter()) } }
