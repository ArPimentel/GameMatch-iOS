// Profil.swift — GameMatch (Direction A)
import SwiftUI

struct Profil: View {
    let profileImageName: String
    let name: String
    let bio: String
    let city: String
    let age: Int
    let yourGames: [String]
    let favoriteGames: [String]
    let favoriteProfiles: [String]
    @State private var rating = 5
    @State private var isLiked = false
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                GMGamerCard(name: name, detail: "\(city) · \(age) ans", imageName: profileImageName, tag: "Profil joueur")
                if !bio.isEmpty { Text(bio).foregroundStyle(GMColor.brandSlate).gmCard() }
                HStack(spacing: 8) { GMChip(text: city, selected: true); GMChip(text: "\(age) ans") }
                section(titre: "Mes jeux", elements: yourGames)
                section(titre: "Jeux favoris", elements: favoriteGames)
                section(titre: "Profils favoris", elements: favoriteProfiles)
                VStack(alignment: .leading, spacing: 10) {
                    GMSectionHeader(title: "Note du joueur")
                    RatingView(rating: $rating)
                }.gmCard()
                GMPrimaryButton(title: isLiked ? "Retirer des favoris" : "Ajouter aux favoris", systemImage: isLiked ? "heart.slash.fill" : "heart.fill") { isLiked.toggle() }
            }.padding(20)
        }.background(GMColor.background.ignoresSafeArea())
    }
    @ViewBuilder private func section(titre: String, elements: [String]) -> some View {
        let visibles = elements.filter { !$0.isEmpty }
        if !visibles.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                GMSectionHeader(title: titre)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) { ForEach(visibles, id: \.self) { GMChip(text: $0) } }
                }
            }.gmCard()
        }
    }
}

struct RatingView: View {
    @Binding var rating: Int
    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...5, id: \.self) { index in
                Button { rating = index } label: {
                    Image(systemName: index <= rating ? "star.fill" : "star").foregroundStyle(GMColor.warning)
                }.buttonStyle(.plain).accessibilityLabel("Note \(index) sur 5")
            }
        }
    }
}

struct Profil_Previews: PreviewProvider {
    static var previews: some View {
        Profil(profileImageName: "yahiko", name: "@Yahiko_Pain", bio: "Joueur passionné, échange et location entre passionnés.", city: "Paris", age: 26, yourGames: ["Zelda"], favoriteGames: ["Zelda", "Mario Kart"], favoriteProfiles: ["@jean_bon"])
    }
}
