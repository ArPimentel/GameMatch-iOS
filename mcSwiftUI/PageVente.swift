// PageVente.swift — GameMatch (Direction A)
import SwiftUI

let typeProduit = ["Console", "Jeu vidéo", "Manette", "Casque virtuel"]
let etatDeProduit = ["Neuf", "Très bon état", "Bon état", "Satisfaisant"]
let prixMinimal = ["10 €", "15 €", "20 €", "25 €", "30 €", "40 €", "50 €"]

/// Formulaire de publication partagé (vente, location, échange).
struct GMPublishForm: View {
    let titre: String
    let sousTitre: String
    let action: String
    @State private var nom = ""
    @State private var type = typeProduit[1]
    @State private var etat = etatDeProduit[1]
    @State private var prix = prixMinimal[2]
    @State private var publie = false
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) { GMSectionHeader(title: titre); Text(sousTitre).font(.subheadline).foregroundStyle(GMColor.textSecondary) }
                VStack(alignment: .leading, spacing: 14) {
                    TextField("Nom du produit", text: $nom)
                    Picker("Type de produit", selection: $type) { ForEach(typeProduit, id: \.self) { Text($0) } }
                    Picker("État", selection: $etat) { ForEach(etatDeProduit, id: \.self) { Text($0) } }
                    Picker("Prix", selection: $prix) { ForEach(prixMinimal, id: \.self) { Text($0) } }
                }.gmCard()
                HStack(spacing: 8) { GMChip(title: type, isSelected: true); GMChip(title: etat); GMPriceBadge(price: prix) }
                if publie { Label("Annonce prête : \(nom.isEmpty ? type : nom) — \(etat), \(prix).", systemImage: "checkmark.circle.fill").foregroundStyle(GMColor.online).gmCard() }
                GMPrimaryButton(title: action, systemImage: "paperplane.fill") { publie = true }
            }.padding(20)
        }.background(GMColor.background.ignoresSafeArea())
    }
}

struct PageVente: View { var body: some View { GMPublishForm(titre: "Vendre un jeu", sousTitre: "Décris ton produit en quelques touches", action: "Publier l'annonce") } }
struct PageVente_Previews: PreviewProvider { static var previews: some View { PageVente() } }
