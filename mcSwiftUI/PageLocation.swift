// PageLocation.swift — GameMatch (Direction A)
import SwiftUI

struct PageLocation: View {
    @State private var debut = Date()
    @State private var fin = Date()
    var body: some View {
        VStack(spacing: 0) {
            GMPublishForm(titre: "Louer un jeu", sousTitre: "Propose ton jeu en location entre joueurs", action: "Publier la location")
            VStack(alignment: .leading, spacing: 10) {
                GMSectionHeader(title: "Période de location")
                DatePicker("Début", selection: $debut, displayedComponents: .date)
                DatePicker("Fin", selection: $fin, in: debut..., displayedComponents: .date)
                HStack(spacing: 8) { GMChip(title: "Remise en main propre", isSelected: true); GMChip(title: "Caution à convenir") }
            }.gmCard().padding(20)
        }.background(GMColor.background.ignoresSafeArea())
    }
}
struct PageLocation_Previews: PreviewProvider { static var previews: some View { PageLocation() } }
