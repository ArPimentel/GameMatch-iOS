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
    @State private var oubli = false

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
                if dejaInscrit { Button("Mot de passe oublié ?") { oubli = true }.font(.subheadline).foregroundStyle(GMColor.action) }
                Button("Voir la démo sans compte") { session.demo = true }.font(.subheadline).foregroundStyle(GMColor.textSecondary)
                SocialLinks()
            }.padding(20)
        }.background(GMColor.background.ignoresSafeArea())
        .sheet(isPresented: $oubli) { MotDePasseOublie(email: email) }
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

/// Champ pour le code à 6 chiffres reçu par e-mail.
struct ChampCode: View {
    @Binding var code: String
    var body: some View {
        TextField("Code à 6 chiffres", text: $code).keyboardType(.numberPad).textContentType(.oneTimeCode)
            .onChange(of: code) { valeur in
                let propre = String(valeur.filter { ("0"..."9").contains($0) }.prefix(6))
                if propre != valeur { code = propre }
            }
    }
}

struct ConfirmerEmail: View {
    @EnvironmentObject private var session: AppSession
    let email: String
    @State private var code = ""
    @State private var occupe = false
    @State private var note: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GMSectionHeader(title: "Confirme ton e-mail")
                Text("Nous avons envoyé un code à \(email). Regarde aussi tes spams.").foregroundStyle(GMColor.textSecondary)
                ChampCode(code: $code).padding(16).gmCard()
                if let note { Text(note).foregroundStyle(GMColor.textPrimary) }
                GMPrimaryButton(title: occupe ? "Un instant…" : "Confirmer", systemImage: "checkmark.circle.fill") { agir { session.update(try await PixolienAPI.shared.verifyEmail(code: code)) } }
                    .disabled(code.count != 6 || occupe).opacity(code.count == 6 && !occupe ? 1 : 0.5)
                Button("Renvoyer le code") { agir { try await PixolienAPI.shared.resendCode(); note = "Un nouveau code est parti." } }.disabled(occupe).foregroundStyle(GMColor.action)
                Button("Me déconnecter") { Task { await session.logout() } }.font(.subheadline).foregroundStyle(GMColor.textSecondary)
            }.padding(20)
        }.background(GMColor.background.ignoresSafeArea())
    }
    private func agir(_ travail: @escaping () async throws -> Void) {
        occupe = true; note = nil
        Task { defer { occupe = false }; do { try await travail() } catch { note = session.explain(error) } }
    }
}

struct MotDePasseOublie: View {
    @EnvironmentObject private var session: AppSession
    @Environment(\.dismiss) private var fermer
    @State var email: String
    @State private var codeEnvoye = false
    @State private var code = ""
    @State private var motDePasse = ""
    @State private var occupe = false
    @State private var note: String?
    private var pret: Bool { !occupe && email.contains("@") && (!codeEnvoye || (code.count == 6 && motDePasse.count >= 8)) }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Adresse e-mail", text: $email).keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled().disabled(codeEnvoye)
                if codeEnvoye {
                    ChampCode(code: $code)
                    SecureField("Nouveau mot de passe (8 caractères minimum)", text: $motDePasse).textContentType(.newPassword)
                }
                if let note { Text(note) }
                Button(occupe ? "Un instant…" : codeEnvoye ? "Changer mon mot de passe" : "Recevoir un code") { Task { await valider() } }.disabled(!pret)
                if codeEnvoye { Button("Recommencer") { codeEnvoye = false; code = ""; note = nil }.disabled(occupe) }
            }
            .navigationTitle("Mot de passe oublié").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { fermer() } } }
        }
    }
    private func valider() async {
        occupe = true; note = nil
        defer { occupe = false }
        do {
            if codeEnvoye {
                let reponse = try await PixolienAPI.shared.resetPassword(email: email, code: code, password: motDePasse)
                fermer(); session.open(reponse)
            } else {
                try await PixolienAPI.shared.forgotPassword(email: email)
                codeEnvoye = true; note = "Si un compte existe avec cette adresse, un code vient de partir. Regarde aussi tes spams."
            }
        } catch { note = session.explain(error) }
    }
}

struct Inscription_Previews: PreviewProvider { static var previews: some View { Inscription().environmentObject(AppSession()) } }
