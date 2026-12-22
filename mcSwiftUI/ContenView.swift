// ContenView.swift — GameMatch (Direction A)
import SwiftUI

struct ContentView: View {
    @StateObject var viewRouter: ViewRouter
    @State private var isLogin = false
    var body: some View {
        Group {
            if isLogin {
                TabView(selection: $viewRouter.currentPage) {
                    Accueil().tabItem { Label("Accueil", systemImage: "house.fill") }.tag(Page.home)
                    Recherche().tabItem { Label("Recherche", systemImage: "magnifyingglass") }.tag(Page.liked)
                    ProfilsMatch(profileImageName: "yahiko", name: "@Yahiko_Pain", bio: "Joueur passionné, échange et location.", city: "Paris", age: 26, yourGames: ["Zelda"], favoriteGames: ["Zelda"], favoriteProfiles: []).tabItem { Label("Matchs", systemImage: "heart.fill") }.tag(Page.profils)
                    ViewMessage().tabItem { Label("Messages", systemImage: "message.fill") }.tag(Page.records)
                    Profil(profileImageName: "jean_bon", name: "@Jean_Bon", bio: "Joueur à Marseille.", city: "Marseille", age: 30, yourGames: ["Mario Kart"], favoriteGames: ["Mario Kart"], favoriteProfiles: []).tabItem { Label("Profil", systemImage: "person.crop.circle.fill") }.tag(Page.user)
                }.tint(GMColor.accent)
            } else {
                Inscription(AccederScreen: $isLogin)
            }
        }
    }
}

struct TopBar: View {
    var body: some View {
        HStack {
            Text("GameMatch").font(.headline).foregroundStyle(GMColor.brandSlate)
            Spacer()
            GMChip(text: "Direction A", selected: true)
        }.padding(.horizontal, 16).padding(.vertical, 10).background(GMColor.surface)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View { ContentView(viewRouter: ViewRouter()) }
}
