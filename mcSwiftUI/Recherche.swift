// Recherche.swift — GameMatch (Direction A)
import SwiftUI

struct Recherche: View {
    @State private var texte = ""
    @State private var console = "Toutes"
    private let consoles = ["Toutes", "PS5", "Xbox", "Switch", "PC"]
    private var resultats: [Jeux] {
        tabJeux2.filter { texte.isEmpty || $0.title.localizedCaseInsensitiveContains(texte) || $0.category.localizedCaseInsensitiveContains(texte) }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    GMSectionHeader(title: "Rechercher un jeu", subtitle: "Suggestions d'articles de la communauté")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(consoles, id: \.self) { item in
                                Button { console = item } label: { GMChip(text: item, selected: console == item) }.buttonStyle(.plain)
                            }
                        }
                    }
                    if resultats.isEmpty {
                        Text("Aucun jeu ne correspond à ta recherche.").foregroundStyle(GMColor.textSecondary).gmCard()
                    } else {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(resultats) { jeux in
                                GMProductCard(title: jeux.title, subtitle: jeux.category, imageName: jeux.image, price: String(format: "%.2f €", jeux.price), tag: console == "Toutes" ? nil : console)
                            }
                        }
                    }
                }.padding(16)
            }
            .background(GMColor.background.ignoresSafeArea())
            .navigationTitle("Recherche")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $texte, prompt: "Nom du jeu ou catégorie")
        }
    }
}

struct Recherche_Previews: PreviewProvider { static var previews: some View { Recherche() } }
