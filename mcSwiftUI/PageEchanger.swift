// PageEchanger.swift — GameMatch (Direction A)
import SwiftUI

struct PageEchanger: View {
    @State private var recherche = ""
    var body: some View {
        VStack(spacing: 0) {
            GMPublishForm(titre: "Échanger un jeu", sousTitre: "Propose un échange entre joueurs", action: "Publier l'échange")
            VStack(alignment: .leading, spacing: 10) {
                GMSectionHeader(title: "Je recherche")
                TextField("Jeu ou console recherché", text: $recherche)
                HStack(spacing: 8) { GMChip(title: "Échange équitable", isSelected: true); GMChip(title: "Remise en main propre") }
            }.gmCard().padding(20)
        }.background(GMColor.background.ignoresSafeArea())
    }
}
struct PageEchanger_Previews: PreviewProvider { static var previews: some View { PageEchanger() } }
