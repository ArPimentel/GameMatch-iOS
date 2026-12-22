// Accueil.swift — GameMatch (Direction A)
import SwiftUI

struct Accueil: View {
    @State private var showSheet = false
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        GMSectionHeader(title: "Bibliothèque des jeux")
                        Text("Acheter, louer ou échanger entre joueurs").font(.subheadline).foregroundStyle(GMColor.textSecondary)
                        HStack(spacing: 8) { GMChip(title: "Vente", isSelected: true); GMChip(title: "Location"); GMChip(title: "Échange") }
                    }.padding(.horizontal, 16)
                    Caroussel(listeJeux: tabJeux2, text: "Vente")
                    Caroussel(listeJeux: tabJeux1, text: "Location")
                    Caroussel(listeJeux: tabJeux, text: "Échange")
                    GMPrimaryButton(title: "Publier un jeu", systemImage: "plus.circle.fill") { showSheet = true }.padding(.horizontal, 16)
                }.padding(.vertical, 16)
            }.background(GMColor.background.ignoresSafeArea())
            .navigationTitle("GameMatch").navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showSheet) { PageVente() }
        }
    }
}

struct Accueil_Previews: PreviewProvider { static var previews: some View { Accueil() } }
