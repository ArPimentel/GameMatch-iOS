// Inscription.swift — GameMatch (Direction A)
import SwiftUI

struct Inscription: View {
    @Binding var AccederScreen: Bool
    @State private var pseudo = ""
    @State private var email = ""
    @State private var motDePasse = ""
    @State private var console = "PS5"
    private let consoles = ["PS5", "Xbox", "Switch", "PC"]
    private var formulaireValide: Bool { !pseudo.isEmpty && email.contains("@") && motDePasse.count >= 6 }
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image("logo").resizable().scaledToFit().frame(height: 90)
                    .accessibilityLabel("Logo GameMatch (image provisoire)")
                GMSectionHeader(title: "Match un jeu, adopte-le", subtitle: "Vente, location et échange entre joueurs")
                VStack(alignment: .leading, spacing: 14) {
                    TextField("Pseudo", text: $pseudo).textInputAutocapitalization(.never)
                    TextField("Adresse e-mail", text: $email).keyboardType(.emailAddress).textInputAutocapitalization(.never)
                    SecureField("Mot de passe (6 caractères minimum)", text: $motDePasse)
                    Text("Console principale").font(.subheadline.weight(.semibold)).foregroundStyle(GMColor.brandSlate)
                    HStack(spacing: 8) {
                        ForEach(consoles, id: \.self) { item in
                            Button { console = item } label: { GMChip(text: item, selected: console == item) }.buttonStyle(.plain)
                        }
                    }
                }.gmCard()
                GMPrimaryButton(title: "Créer mon compte", systemImage: "person.crop.circle.badge.checkmark") {
                    if formulaireValide { AccederScreen = true }
                }.opacity(formulaireValide ? 1 : 0.45)
                Button("J'ai déjà un compte") { AccederScreen = true }
                    .font(.subheadline.weight(.semibold)).foregroundStyle(GMColor.accent)
            }.padding(20)
        }.background(GMColor.background.ignoresSafeArea())
    }
}

struct Inscription_Previews: PreviewProvider {
    static var previews: some View { Inscription(AccederScreen: .constant(false)) }
}
