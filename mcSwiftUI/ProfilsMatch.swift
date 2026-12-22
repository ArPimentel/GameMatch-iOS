// ProfilsMatch.swift — GameMatch (Direction A)
import SwiftUI

/// Profil proposé en match : réutilise Profil pour rester cohérent.
struct ProfilsMatch: View {
    let profileImageName: String
    let name: String
    let bio: String
    let city: String
    let age: Int
    let yourGames: [String]
    let favoriteGames: [String]
    let favoriteProfiles: [String]
    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                GMSectionHeader(title: "Profil compatible", subtitle: "Mêmes envies de jeu, même ville")
                HStack(spacing: 8) { GMChip(text: "Match", selected: true); GMChip(text: city) }
            }.gmCard().padding([.horizontal, .top], 20)
            Profil(profileImageName: profileImageName, name: name, bio: bio, city: city, age: age, yourGames: yourGames, favoriteGames: favoriteGames, favoriteProfiles: favoriteProfiles)
        }.background(GMColor.background.ignoresSafeArea())
    }
}

struct ProfilsMatch_Previews: PreviewProvider {
    static var previews: some View {
        ProfilsMatch(profileImageName: "yahiko", name: "@Yahiko_Pain", bio: "Joueur passionné.", city: "Paris", age: 26, yourGames: ["Zelda"], favoriteGames: ["Zelda"], favoriteProfiles: [])
    }
}
