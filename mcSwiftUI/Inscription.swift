// Inscription.swift — Pixolien
import SwiftUI

struct Inscription: View {
    @EnvironmentObject private var session: AppSession
    @State private var dejaInscrit = false
    @State private var pseudo = ""
    @State private var email = ""
    @State private var motDePasse = ""
    @State private var ville = "Lille"
    @State private var console = pixolienConsoles[0]
    @State private var majeur = false
    @State private var occupe = false
    @State private var erreur: String?

    private var formulaireValide: Bool {
        let connexion = email.contains("@") && !motDePasse.isEmpty
        return !occupe && (dejaInscrit ? connexion : connexion && pseudo.count >= 3 && motDePasse.count >= 8 && !ville.isEmpty && majeur)
    }
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image("logo").resizable().scaledToFit().frame(height: 90).accessibilityLabel("Logo Pixolien")
                VStack(alignment: .leading, spacing: 6) {
                    GMSectionHeader(title: "Trouve des gamers près de toi")
                    Text("Vente, location, achat et échange entre gamers").font(.subheadline).foregroundStyle(GMColor.textSecondary)
                }
                VStack(alignment: .leading, spacing: 14) {
                    if !dejaInscrit { TextField("Pseudo (3 caractères minimum)", text: $pseudo).textInputAutocapitalization(.never).autocorrectionDisabled() }
                    TextField("Adresse e-mail", text: $email).keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled().textContentType(.username)
                    SecureField(dejaInscrit ? "Mot de passe" : "Mot de passe (8 caractères minimum)", text: $motDePasse).textContentType(dejaInscrit ? .password : .newPassword)
                    if !dejaInscrit {
                        TextField("Ville", text: $ville)
                        Picker("Console principale", selection: $console) { ForEach(pixolienConsoles, id: \.self) { Text($0) } }
                        Toggle("J'ai 18 ans ou plus", isOn: $majeur)
                    }
                }.padding(16).gmCard()
                if let erreur { Text(erreur).foregroundStyle(GMColor.favorite) }
                GMPrimaryButton(title: occupe ? "Un instant…" : dejaInscrit ? "Me connecter" : "Créer mon compte", systemImage: "person.crop.circle.badge.checkmark") { Task { await valider() } }
                    .disabled(!formulaireValide).opacity(formulaireValide ? 1 : 0.5)
                Button(dejaInscrit ? "Créer un compte" : "J'ai déjà un compte") { dejaInscrit.toggle(); erreur = nil }.font(.subheadline.weight(.semibold)).foregroundStyle(GMColor.action)
                Button("Voir la démo sans compte") { session.demo = true }.font(.subheadline).foregroundStyle(GMColor.textSecondary)
                SocialLinks()
            }.padding(20)
        }.background(GMColor.background.ignoresSafeArea())
    }
    private func valider() async {
        occupe = true; erreur = nil
        defer { occupe = false }
        do {
            session.open(dejaInscrit ? try await PixolienAPI.shared.login(email: email, password: motDePasse)
                : try await PixolienAPI.shared.register(pseudo: pseudo, email: email, password: motDePasse, console: console, city: ville))
        } catch { erreur = session.explain(error) }
    }
}

struct Inscription_Previews: PreviewProvider { static var previews: some View { Inscription().environmentObject(AppSession()) } }
