import SwiftUI

struct ProfilView: View {
    @EnvironmentObject var store: GameMatchStore
    @State private var showPayment = false
    @State private var showSettings = false
    @State private var showEditProfile = false
    @State private var showContact = false
    @State private var showReport = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                identityCard

                GMPrimaryButton(title: "Modifier le profil", systemImage: "pencil") {
                    showEditProfile = true
                }

                HStack(spacing: 10) {
                    stat("12", "Jeux")
                    stat("8", "Ventes")
                    stat("3", "Locations")
                    stat("5", "Échanges")
                }

                Button {
                    showPayment = true
                } label: {
                    HStack {
                        Image(systemName: "creditcard.fill")
                            .foregroundColor(GMColor.cyan)
                        Text("Paiement et cartes")
                            .fontWeight(.semibold)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(GMColor.textSecondary)
                    }
                    .padding(18)
                    .gmCard()
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Mes favoris")
                        .font(.headline)
                    let favorites = store.games.filter { store.favoriteIDs.contains($0.id) }
                    if favorites.isEmpty {
                        Text("Aucun favori pour l'instant. Touche le cœur d'un jeu pour l'ajouter.")
                            .foregroundColor(GMColor.textSecondary)
                    } else {
                        ForEach(favorites) { game in
                            HStack {
                                Text(game.emoji)
                                Text(game.title)
                                Spacer()
                                Text(game.type.rawValue)
                                    .foregroundColor(GMColor.textSecondary)
                            }
                        }
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .gmCard()

                VStack(spacing: 0) {
                    profileRow("Paramètres", icon: "gearshape.fill") { showSettings = true }
                    Divider().background(GMColor.border)
                    profileRow("Contactez-nous", icon: "envelope.fill") { showContact = true }
                    Divider().background(GMColor.border)
                    profileRow("Signaler un souci", icon: "flag.fill") { showReport = true }
                }
                .gmCard()

                Button(role: .destructive) {
                    store.isLoggedIn = false
                } label: {
                    Label("Se déconnecter", systemImage: "rectangle.portrait.and.arrow.right")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(GMColor.surface)
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(GMColor.border))
                }
            }
            .padding(18)
        }
        .sheet(isPresented: $showPayment) {
            PaymentView(label: "Paiement et cartes", amount: 0)
                .environmentObject(store)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView().environmentObject(store)
        }
        .sheet(isPresented: $showEditProfile) {
            EditProfileView().environmentObject(store)
        }
        .sheet(isPresented: $showContact) {
            ContactView().environmentObject(store)
        }
        .sheet(isPresented: $showReport) {
            ReportView(subject: "Un souci dans l'application")
                .environmentObject(store)
        }
    }

    // Petite carte d'identité violet/cyan, identité de l'application.
    private var identityCard: some View {
        HStack(spacing: 16) {
            MegaDrivePad(width: 104)
            VStack(alignment: .leading, spacing: 4) {
                Text(store.pseudo)
                    .font(.title3.bold())
                HStack {
                    Text(store.city)
                    RatingLabel(rating: 4.9)
                }
                .font(.subheadline)
                Text(store.bio)
                    .font(.caption)
                    .lineLimit(2)
                Text("Plateforme préférée : \(store.favoritePlatform)")
                    .font(.caption.bold())
                    .foregroundColor(GMColor.cyan)
            }
            Spacer()
        }
        .padding(18)
        .background(
            LinearGradient(colors: [GMColor.violet.opacity(0.85), GMColor.cyan.opacity(0.45)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(22)
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(GMColor.cyan.opacity(0.7), lineWidth: 1.5))
    }

    private func profileRow(_ title: String, icon: String,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon).foregroundColor(GMColor.cyan)
                Text(title).fontWeight(.semibold).foregroundColor(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(GMColor.textSecondary)
            }
            .padding(18)
        }
        .buttonStyle(.plain)
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 3) {
            Text(value).font(.title3.bold())
            Text(label)
                .font(.caption)
                .foregroundColor(GMColor.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .gmCard()
    }
}

// Paiement simulé : cartes masquées, aucun débit réel,
// aucune donnée bancaire complète conservée.
struct PaymentView: View {
    @EnvironmentObject var store: GameMatchStore
    let label: String
    let amount: Int
    @Environment(\.dismiss) var dismiss

    @State private var selectedCard: UUID?
    @State private var newCardNumber = ""
    @State private var bankCode = ""
    @State private var iban = ""
    @State private var step = 0 // 0 choix, 1 code banque, 2 confirmé
    @State private var reference = ""

    var body: some View {
        NavigationStack {
            ZStack {
                GMColor.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack(spacing: 14) {
                            MegaDrivePad(width: 84)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(label).font(.headline)
                                if amount > 0 {
                                    Text("\(amount) €")
                                        .font(.title2.bold())
                                        .foregroundColor(GMColor.cyan)
                                }
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .gmCard()

                        if step == 2 {
                            confirmation
                        } else if step == 1 {
                            bankCodeStep
                        } else {
                            paymentChoices
                        }

                        cardsSection
                        ibanSection
                        historySection
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Paiement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var paymentChoices: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Cartes sauvegardées").font(.headline)
            ForEach(store.savedCards) { card in
                Button {
                    selectedCard = card.id
                } label: {
                    HStack {
                        Image(systemName: "creditcard.fill")
                            .foregroundColor(GMColor.cyan)
                        Text("\(card.brand) •••• \(card.last4)")
                            .fontWeight(.semibold)
                        Spacer()
                        if selectedCard == card.id {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(GMColor.cyan)
                        }
                    }
                    .padding(16)
                    .gmCard()
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 12) {
                walletButton("Apple Pay", icon: "apple.logo")
                walletButton("Google Pay", icon: "g.circle.fill")
            }

            if amount > 0 {
                GMPrimaryButton(title: "Payer \(amount) €", systemImage: "lock.fill") {
                    step = 1
                }
            }
            Text("Simulation : carte de test 4242…, aucun débit réel.")
                .font(.caption)
                .foregroundColor(GMColor.textSecondary)
        }
    }

    private func walletButton(_ title: String, icon: String) -> some View {
        Button {
            if amount > 0 { step = 1 }
        } label: {
            Label(title, systemImage: icon)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .foregroundColor(.black)
                .background(Color.white)
                .cornerRadius(14)
        }
        .buttonStyle(.plain)
    }

    private var bankCodeStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Validation de ta banque").font(.headline)
            Text("Code de démonstration : 123456")
                .foregroundColor(GMColor.textSecondary)
            GMTextField(title: "Code à 6 chiffres", text: $bankCode, keyboard: .numberPad)
            GMPrimaryButton(title: "Valider", systemImage: "checkmark.shield.fill") {
                if bankCode == "123456" {
                    reference = store.recordPayment(label: label, amount: amount)
                    step = 2
                }
            }
        }
    }

    private var confirmation: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 54))
                .foregroundColor(GMColor.cyan)
            Text("Paiement confirmé").font(.title3.bold())
            Text("Reçu \(reference) · \(amount) €")
                .foregroundColor(GMColor.textSecondary)
            GMPrimaryButton(title: "Terminé") { dismiss() }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .gmCard()
    }

    private var cardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ajouter une carte").font(.headline)
            GMTextField(title: "Numéro de carte", text: $newCardNumber, keyboard: .numberPad)
            Button("Sauvegarder la carte (masquée)") {
                store.addCard(number: newCardNumber)
                newCardNumber = ""
            }
            .foregroundColor(GMColor.cyan)
            Text("Seuls les 4 derniers chiffres sont gardés.")
                .font(.caption)
                .foregroundColor(GMColor.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gmCard()
    }

    private var ibanSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recevoir l'argent de tes ventes").font(.headline)
            if store.ibanMasked.isEmpty {
                GMTextField(title: "IBAN", text: $iban)
                Button("Enregistrer l'IBAN (masqué)") {
                    let clean = iban.replacingOccurrences(of: " ", with: "")
                    if clean.count > 4 {
                        store.ibanMasked = "•••• " + String(clean.suffix(4))
                    }
                    iban = ""
                }
                .foregroundColor(GMColor.cyan)
            } else {
                Label("IBAN \(store.ibanMasked)", systemImage: "building.columns.fill")
                    .foregroundColor(GMColor.cyan)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gmCard()
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Historique des paiements").font(.headline)
            if store.payments.isEmpty {
                Text("Aucun paiement pour l'instant.")
                    .foregroundColor(GMColor.textSecondary)
            } else {
                ForEach(store.payments) { payment in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(payment.label)
                            Text(payment.reference)
                                .font(.caption)
                                .foregroundColor(GMColor.textSecondary)
                        }
                        Spacer()
                        Text("\(payment.amount) €")
                            .fontWeight(.bold)
                            .foregroundColor(GMColor.cyan)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gmCard()
    }
}

// MARK: - Paramètres : confidentialité, sécurité, cartes, vie privée, confort visuel

struct SettingsView: View {
    @EnvironmentObject var store: GameMatchStore
    @Environment(\.dismiss) var dismiss
    @State private var showPayment = false
    @State private var showContact = false
    @State private var showReport = false
    @State private var confirmDeleteAccount = false

    var body: some View {
        NavigationStack {
            ZStack {
                GMColor.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        section("Confidentialité et vie privée") {
                            toggleRow("Profil visible des autres gamers", isOn: $store.profileVisible)
                            toggleRow("Afficher seulement ma ville, jamais mon adresse", isOn: $store.cityOnly)
                            toggleRow("Messages seulement après un match", isOn: $store.messagesFromMatchesOnly)
                            Text("La carte montre une zone approximative par ville. Ton adresse exacte n'est jamais publique.")
                                .font(.caption)
                                .foregroundColor(GMColor.textSecondary)
                        }

                        section("Sécurité du profil") {
                            infoRow("Mot de passe", value: "Protégé, jamais affiché")
                            infoRow("Validation des matchs", value: "Mutuelle avant les détails")
                            infoRow("Trace des matchs", value: "Privée et horodatée")
                            blockedList
                        }

                        section("Cartes bancaires") {
                            Text("Simulation : aucun vrai débit, aucune donnée bancaire réelle stockée. Seuls les 4 derniers chiffres sont gardés, masqués.")
                                .font(.caption)
                                .foregroundColor(GMColor.textSecondary)
                            ForEach(store.savedCards) { card in
                                HStack {
                                    Image(systemName: "creditcard.fill")
                                        .foregroundColor(GMColor.cyan)
                                    Text("\(card.brand) •••• \(card.last4)")
                                    Spacer()
                                    Button("Retirer") {
                                        store.savedCards.removeAll { $0.id == card.id }
                                    }
                                    .foregroundColor(.red)
                                }
                            }
                            Button("Gérer mes cartes et paiements") { showPayment = true }
                                .foregroundColor(GMColor.cyan)
                        }

                        section("Confort visuel") {
                            toggleRow("Texte plus grand", isOn: $store.largeText)
                            toggleRow("Réduire les animations", isOn: $store.reduceAnimations)
                            toggleRow("Contraste renforcé", isOn: $store.highContrast)
                            Text("Interface sombre violet et cyan, navigation à 5 boutons pour rester légère.")
                                .font(.caption)
                                .foregroundColor(GMColor.textSecondary)
                        }

                        section("Aide") {
                            Button("Contactez-nous") { showContact = true }
                                .foregroundColor(GMColor.cyan)
                            Button("Signaler un souci") { showReport = true }
                                .foregroundColor(GMColor.cyan)
                        }

                        Button(role: .destructive) {
                            confirmDeleteAccount = true
                        } label: {
                            Label("Supprimer mon compte", systemImage: "trash.fill")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(GMColor.surface)
                                .cornerRadius(16)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.red.opacity(0.5)))
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Paramètres")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
            .sheet(isPresented: $showPayment) {
                PaymentView(label: "Paiement et cartes", amount: 0)
                    .environmentObject(store)
            }
            .sheet(isPresented: $showContact) {
                ContactView().environmentObject(store)
            }
            .sheet(isPresented: $showReport) {
                ReportView(subject: "Un souci dans l'application")
                    .environmentObject(store)
            }
            .confirmationDialog("Supprimer ton compte ?",
                                isPresented: $confirmDeleteAccount, titleVisibility: .visible) {
                Button("Supprimer mon compte", role: .destructive) {
                    store.deleteAccount()
                    dismiss()
                }
                Button("Annuler", role: .cancel) {}
            } message: {
                Text("Ton profil, tes favoris, tes conversations et tes cartes simulées seront supprimés de cet appareil.")
            }
        }
        .preferredColorScheme(.dark)
    }

    private func section<Content: View>(_ title: String,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(.headline)
            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gmCard()
    }

    private func toggleRow(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .tint(GMColor.violet)
    }

    private func infoRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .font(.caption)
                .foregroundColor(GMColor.textSecondary)
                .multilineTextAlignment(.trailing)
        }
    }

    private var blockedList: some View {
        let blocked = store.gamers.filter { store.blockedGamerIDs.contains($0.id) }
        return Group {
            if blocked.isEmpty {
                Text("Aucun gamer bloqué.")
                    .font(.caption)
                    .foregroundColor(GMColor.textSecondary)
            } else {
                ForEach(blocked) { gamer in
                    HStack {
                        Text("Bloqué : \(gamer.pseudo)")
                        Spacer()
                        Button("Débloquer") { store.unblockGamer(gamer) }
                            .foregroundColor(GMColor.cyan)
                    }
                }
            }
        }
    }
}

struct EditProfileView: View {
    @EnvironmentObject var store: GameMatchStore
    @Environment(\.dismiss) var dismiss
    @State private var pseudo = ""
    @State private var city = ""
    @State private var bio = ""
    @State private var platform = "PS5"
    @State private var saved = false

    var body: some View {
        NavigationStack {
            ZStack {
                GMColor.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        MegaDrivePad(width: 120)
                            .frame(maxWidth: .infinity)
                        GMTextField(title: "Pseudo", text: $pseudo)
                        GMTextField(title: "Ville (jamais ton adresse exacte)", text: $city)
                        GMTextField(title: "Bio", text: $bio)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Plateforme préférée")
                                .font(.caption)
                                .foregroundColor(GMColor.textSecondary)
                            Picker("Plateforme", selection: $platform) {
                                ForEach(["PS5", "PS4", "Switch", "Xbox", "Rétro"], id: \.self) {
                                    Text($0).tag($0)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                        if saved {
                            Text("Profil enregistré.")
                                .foregroundColor(GMColor.cyan)
                                .fontWeight(.semibold)
                        }
                        GMPrimaryButton(title: "Enregistrer mon profil", systemImage: "checkmark") {
                            store.pseudo = pseudo.isEmpty ? store.pseudo : pseudo
                            store.city = city.isEmpty ? store.city : city
                            store.bio = bio
                            store.favoritePlatform = platform
                            saved = true
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Modifier le profil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
            .onAppear {
                pseudo = store.pseudo
                city = store.city
                bio = store.bio
                platform = store.favoritePlatform
            }
        }
        .preferredColorScheme(.dark)
    }
}

// Contactez-nous : soucis, questions et suggestions.
struct ContactView: View {
    @EnvironmentObject var store: GameMatchStore
    @Environment(\.dismiss) var dismiss
    @State private var category = "Question"
    @State private var message = ""
    @State private var reference = ""

    var body: some View {
        NavigationStack {
            ZStack {
                GMColor.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        if reference.isEmpty {
                            Text("Un souci, une question, une suggestion ? Écris-nous, on te répond.")
                                .foregroundColor(GMColor.textSecondary)
                            Picker("Sujet", selection: $category) {
                                ForEach(["Souci", "Question", "Suggestion", "Paiement", "Compte"], id: \.self) {
                                    Text($0).tag($0)
                                }
                            }
                            .pickerStyle(.segmented)
                            GMTextField(title: "Ton message", text: $message)
                            GMPrimaryButton(title: "Envoyer", systemImage: "paperplane.fill") {
                                guard !message.isEmpty else { return }
                                reference = store.submitReport(category: "Contact · \(category)",
                                                               subject: category, detail: message)
                            }
                        } else {
                            confirmation(icon: "envelope.badge.fill",
                                         title: "Message envoyé",
                                         lines: [
                                            "Référence : \(reference)",
                                            "Sujet : \(category)",
                                            "On te répond dans l'application. Garde ta référence pour le suivi."
                                         ])
                            GMPrimaryButton(title: "Terminé") { dismiss() }
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Contactez-nous")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// Signaler un souci : catégories, formulaire, confirmation complète.
struct ReportView: View {
    @EnvironmentObject var store: GameMatchStore
    let subject: String
    @Environment(\.dismiss) var dismiss
    @State private var category = "Comportement"
    @State private var detail = ""
    @State private var reference = ""

    private let categories = ["Comportement", "Arnaque", "Jeu non conforme",
                              "Paiement", "Rencontre", "Autre"]

    var body: some View {
        NavigationStack {
            ZStack {
                GMColor.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        if reference.isEmpty {
                            Text("Tu signales : \(subject)")
                                .font(.headline)
                            Text("Choisis une catégorie, explique le souci. Ton signalement reste privé, l'autre gamer n'est pas prévenu par toi.")
                                .font(.subheadline)
                                .foregroundColor(GMColor.textSecondary)

                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(categories, id: \.self) { item in
                                    Chip(title: item, isSelected: category == item) {
                                        category = item
                                    }
                                }
                            }

                            GMTextField(title: "Décris le souci", text: $detail)

                            GMPrimaryButton(title: "Envoyer le signalement", systemImage: "flag.fill") {
                                guard !detail.isEmpty else { return }
                                reference = store.submitReport(category: category,
                                                               subject: subject, detail: detail)
                            }
                        } else {
                            confirmation(icon: "checkmark.shield.fill",
                                         title: "Signalement reçu",
                                         lines: [
                                            "Référence : \(reference)",
                                            "Catégorie : \(category)",
                                            "Concerné : \(subject)",
                                            "Prochaines étapes : vérification du profil et des messages, puis décision. Tu peux aussi bloquer ce gamer depuis son profil."
                                         ])
                            GMPrimaryButton(title: "Terminé") { dismiss() }
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Signaler un souci")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

private func confirmation(icon: String, title: String, lines: [String]) -> some View {
    VStack(spacing: 14) {
        Image(systemName: icon)
            .font(.system(size: 54))
            .foregroundColor(GMColor.cyan)
        Text(title).font(.title3.bold())
        ForEach(lines, id: \.self) { line in
            Text(line)
                .foregroundColor(GMColor.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
    .padding(22)
    .frame(maxWidth: .infinity)
    .gmCard()
}
