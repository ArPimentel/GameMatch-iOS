// Accueil.swift — GameMatch (Direction A)
import SwiftUI

struct Accueil: View {
    @State private var showSheet = false
    private let jeuxVente = [vg1, vg2, vg3, vg4, vg5, vg6, vg7, vg8, vg9]
    private let jeuxLocation = [vgL1, vgL2, vgL3, vgL4, vgL5, vgL6, vgL7, vgL8, vgL9]
    private let jeuxEchange = [vgE1, vgE2, vgE3, vgE4, vgE5, vgE6, vgE7, vgE8, vgE9]
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        GMSectionHeader(title: "Bibliothèque des jeux", subtitle: "Acheter, louer ou échanger entre joueurs")
                        HStack(spacing: 8) { GMChip(text: "Vente", selected: true); GMChip(text: "Location"); GMChip(text: "Échange") }
                    }.padding(.horizontal, 16)
                    Caroussel(listeJeux: jeuxVente, text: "Vente")
                    Caroussel(listeJeux: jeuxLocation, text: "Location")
                    Caroussel(listeJeux: jeuxEchange, text: "Échange")
                    GMPrimaryButton(title: "Publier un jeu", systemImage: "plus.circle.fill") { showSheet = true }
                        .padding(.horizontal, 16)
                }.padding(.vertical, 16)
            }
            .background(GMColor.background.ignoresSafeArea())
            .navigationTitle("GameMatch")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showSheet) { PageVente() }
        }
    }
}

struct Accueil_Previews: PreviewProvider { static var previews: some View { Accueil() } }
