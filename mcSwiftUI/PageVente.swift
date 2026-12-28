import SwiftUI

struct PublierView: View {
    @EnvironmentObject var store: GameMatchStore
    @Binding var tab: GMTab
    @State private var type: OfferType = .vente
    @State private var title = ""
    @State private var platform = "PS5"
    @State private var price = ""
    @State private var confirmation = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 14) {
                    MegaDrivePad(width: 84)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Publier une annonce")
                            .font(.title2.bold())
                        Text("Vente, location ou échange")
                            .foregroundColor(GMColor.textSecondary)
                    }
                }

                Picker("Type", selection: $type) {
                    ForEach(OfferType.allCases) { offer in
                        Text(offer.rawValue).tag(offer)
                    }
                }
                .pickerStyle(.segmented)

                GMTextField(title: "Titre du jeu", text: $title)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Plateforme")
                        .font(.caption)
                        .foregroundColor(GMColor.textSecondary)
                    Picker("Plateforme", selection: $platform) {
                        ForEach(["PS5", "PS4", "Switch", "Xbox", "Rétro"], id: \.self) {
                            Text($0).tag($0)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                if type != .echange {
                    GMTextField(title: type == .vente ? "Prix (€)" : "Prix par semaine (€)",
                                text: $price, keyboard: .numberPad)
                }

                if type != .vente {
                    HStack {
                        Image(systemName: "shield.fill")
                            .foregroundColor(GMColor.cyan)
                        Text("Caution : 200 €, remboursée au retour du jeu.")
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .gmCard()
                }

                if !confirmation.isEmpty {
                    Text(confirmation)
                        .foregroundColor(GMColor.cyan)
                        .fontWeight(.semibold)
                }

                GMPrimaryButton(title: "Publier", systemImage: "plus.circle.fill") {
                    publish()
                }
            }
            .padding(18)
        }
    }

    private func publish() {
        let cleanTitle = title.trimmingCharacters(in: .whitespaces)
        guard !cleanTitle.isEmpty else {
            confirmation = "Donne un titre à ton jeu."
            return
        }
        store.publish(title: cleanTitle, platform: platform, type: type,
                      price: Int(price) ?? 0)
        confirmation = "Annonce publiée, visible dans l'accueil."
        title = ""
        price = ""
        tab = .accueil
    }
}
