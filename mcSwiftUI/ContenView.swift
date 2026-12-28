import SwiftUI

enum GMTab: String, CaseIterable {
    case accueil = "Accueil"
    case gamers = "Gamers"
    case publier = "Publier"
    case messages = "Messages"
    case profil = "Profil"
}

struct ContentView: View {
    @EnvironmentObject var store: GameMatchStore
    @State private var tab: GMTab = .accueil

    var body: some View {
        ZStack {
            GMColor.background.ignoresSafeArea()
            if store.isLoggedIn {
                VStack(spacing: 0) {
                    header
                    Group {
                        switch tab {
                        case .accueil: AccueilView()
                        case .gamers: GamersView()
                        case .publier: PublierView(tab: $tab)
                        case .messages: MessagesView()
                        case .profil: ProfilView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    bottomNav
                }
            } else {
                InscriptionView()
            }
        }
        .foregroundColor(.white)
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(spacing: 12) {
            MegaDrivePad(width: 64)
            VStack(alignment: .leading, spacing: 2) {
                Text("GameMatch")
                    .font(.title3.bold())
                Text("Trouve des gamers, échange tes jeux")
                    .font(.caption)
                    .foregroundColor(GMColor.textSecondary)
            }
            Spacer()
            Image(systemName: "bell")
                .foregroundColor(GMColor.cyan)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }

    // Barre de navigation : 5 boutons maximum, Publier centré et surélevé.
    private var bottomNav: some View {
        HStack(alignment: .bottom) {
            navButton(.accueil, icon: nil) // manette Mega Drive, comme le logo
            navButton(.gamers, icon: "person.2.fill")
            publishButton
            navButton(.messages, icon: "message.fill")
            navButton(.profil, icon: "person.crop.circle.fill")
        }
        .padding(.horizontal, 10)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(GMColor.surface)
        .overlay(Rectangle().fill(GMColor.border).frame(height: 1), alignment: .top)
    }

    private func navButton(_ item: GMTab, icon: String?) -> some View {
        Button {
            tab = item
        } label: {
            VStack(spacing: 4) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 21))
                        .frame(height: 26)
                } else {
                    MegaDrivePad(width: 46)
                        .frame(height: 26)
                        .opacity(tab == item ? 1 : 0.55)
                }
                Text(item.rawValue)
                    .font(.caption2.weight(.medium))
            }
            .frame(maxWidth: .infinity)
            .foregroundColor(tab == item ? GMColor.cyan : GMColor.textSecondary)
        }
        .buttonStyle(.plain)
    }

    private var publishButton: some View {
        Button {
            tab = .publier
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [GMColor.violet, GMColor.cyan],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 56, height: 56)
                        .shadow(color: GMColor.violet.opacity(0.6), radius: 10, y: 4)
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
                .offset(y: -14)
                Text("Publier")
                    .font(.caption2.weight(.medium))
                    .offset(y: -12)
            }
            .frame(maxWidth: .infinity)
            .foregroundColor(tab == .publier ? GMColor.cyan : GMColor.textSecondary)
        }
        .buttonStyle(.plain)
    }
}

struct InscriptionView: View {
    @EnvironmentObject var store: GameMatchStore
    @State private var pseudo = ""
    @State private var email = ""
    @State private var password = ""
    @State private var isLogin = false
    @State private var error = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                Spacer(minLength: 40)
                MegaDrivePad(width: 190)
                VStack(spacing: 6) {
                    Text("GameMatch")
                        .font(.largeTitle.bold())
                    Text("Trouve des gamers, échange tes jeux.")
                        .foregroundColor(GMColor.textSecondary)
                }

                Picker("Mode", selection: $isLogin) {
                    Text("Inscription").tag(false)
                    Text("Connexion").tag(true)
                }
                .pickerStyle(.segmented)

                if !isLogin {
                    GMTextField(title: "Pseudo", text: $pseudo)
                }
                GMTextField(title: "E-mail", text: $email, keyboard: .emailAddress)
                GMTextField(title: "Mot de passe", text: $password, isSecure: true)

                if !error.isEmpty {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }

                GMPrimaryButton(title: isLogin ? "Se connecter" : "Créer mon compte") {
                    submit()
                }

                Text("Simulation : aucun vrai compte n'est créé, rien n'est envoyé à un serveur.")
                    .font(.caption)
                    .foregroundColor(GMColor.textSecondary)
                    .multilineTextAlignment(.center)
                Spacer(minLength: 30)
            }
            .padding(.horizontal, 24)
        }
    }

    private func submit() {
        if email.contains("@") && password.count >= 4 && (isLogin || !pseudo.isEmpty) {
            store.pseudo = pseudo.isEmpty ? "Arturo" : pseudo
            store.isLoggedIn = true
        } else {
            error = "Vérifie le pseudo, l'e-mail et le mot de passe (4 caractères minimum)."
        }
    }
}
