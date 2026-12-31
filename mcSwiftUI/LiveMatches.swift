// LiveMatches.swift — Pixolien : swipe, matchs, messages et profil réels.
import SwiftUI

struct LiveSwipe: View {
    @EnvironmentObject private var session: AppSession
    @State private var gamers: [Gamer] = []
    @State private var loaded = false
    @State private var busy = false
    @State private var note: String?
    @State private var offset: CGFloat = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: GMSpacing.l) {
                if let note { Text(note).font(GMFont.body.weight(.semibold)).foregroundColor(GMColor.textPrimary).multilineTextAlignment(.center) }
                if let gamer = gamers.first {
                    VStack(alignment: .leading, spacing: GMSpacing.m) {
                        Circle().fill(GMColor.brandSlate).frame(width: 96, height: 96)
                            .overlay(Text(gamer.pseudo.prefix(2).uppercased()).font(GMFont.title).foregroundColor(.white)).frame(maxWidth: .infinity)
                        Text(gamer.pseudo).font(GMFont.title).foregroundColor(GMColor.textPrimary)
                        HStack { GMChip(title: gamer.city, isSelected: true); GMChip(title: gamer.console) }
                        Text(gamer.bio.isEmpty ? "Pas encore de présentation." : gamer.bio).foregroundColor(GMColor.textSecondary)
                    }
                    .padding(GMSpacing.l).frame(maxWidth: .infinity, alignment: .leading).gmCard()
                    .offset(x: offset).rotationEffect(.degrees(offset / 20))
                    .gesture(DragGesture().onChanged { offset = $0.translation.width }.onEnded { drag in
                        if abs(drag.translation.width) > 110 { decide(gamer, drag.translation.width > 0) } else { withAnimation { offset = 0 } }
                    })
                    HStack(spacing: GMSpacing.xl) {
                        round("xmark", GMColor.brandSlate, "Passer") { decide(gamer, false) }
                        round("heart.fill", GMColor.favorite, "J'aime") { decide(gamer, true) }
                    }.disabled(busy)
                } else if loaded {
                    Text("Tu as vu tous les gamers pour l'instant. Reviens bientôt !").foregroundColor(GMColor.textSecondary).multilineTextAlignment(.center)
                    GMPrimaryButton(title: "Actualiser", systemImage: "arrow.clockwise") { Task { await load() } }
                } else if note == nil { ProgressView() }
                Spacer()
            }
            .padding(GMSpacing.l).background(GMColor.background.ignoresSafeArea())
            .navigationTitle("Gamers").navigationBarTitleDisplayMode(.inline)
            .task { if gamers.isEmpty { await load() } }
        }
    }
    private func round(_ icon: String, _ color: Color, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: icon).font(.title2.bold()).foregroundColor(.white).frame(width: 64, height: 64).background(color).clipShape(Circle()) }.accessibilityLabel(label)
    }
    private func load() async {
        do { gamers = try await PixolienAPI.shared.suggestions(); loaded = true; note = nil } catch { note = session.explain(error); loaded = true }
    }
    private func decide(_ gamer: Gamer, _ liked: Bool) {
        guard !busy else { return }
        busy = true
        Task {
            defer { busy = false; offset = 0 }
            do {
                let reply = try await PixolienAPI.shared.swipe(gamer.id, liked: liked)
                gamers.removeAll { $0.id == gamer.id }
                note = reply.matched ? "C'est un match avec \(gamer.pseudo) ! Écris-lui dans Messages." : nil
                if gamers.isEmpty { let more = try await PixolienAPI.shared.suggestions(); gamers = more }
            } catch let error as APIError where error.status == 404 { gamers.removeAll { $0.id == gamer.id } } catch { note = session.explain(error) }
        }
    }
}

struct LiveMatches: View {
    @EnvironmentObject private var session: AppSession
    @State private var matches: [GamerMatch] = []
    @State private var loaded = false
    @State private var error: String?

    var body: some View {
        NavigationStack {
            List {
                if let error { Text(error).foregroundColor(GMColor.favorite) }
                if loaded && matches.isEmpty && error == nil { Text("Pas encore de match. Va swiper quelques gamers !").foregroundColor(GMColor.textSecondary) }
                ForEach(matches) { match in
                    NavigationLink { LiveChat(match: match) } label: {
                        VStack(alignment: .leading, spacing: GMSpacing.xs) {
                            Text(match.pseudo).font(GMFont.body.weight(.semibold))
                            Text(match.lastMessage ?? "Dis bonjour !").font(GMFont.secondary).foregroundColor(GMColor.textSecondary).lineLimit(1)
                        }
                    }
                }
            }
            .navigationTitle("Messages").refreshable { await load() }
            .onAppear { Task { await load() } }
        }
    }
    private func load() async {
        do { matches = try await PixolienAPI.shared.matches(); error = nil; loaded = true } catch { self.error = session.explain(error) ?? self.error }
    }
}

struct LiveChat: View {
    @EnvironmentObject private var session: AppSession
    @Environment(\.dismiss) private var dismiss
    let match: GamerMatch
    @State private var messages: [APIMessage] = []
    @State private var text = ""
    @State private var sending = false
    @State private var note: String?
    @State private var reporting = false
    @State private var blocking = false
    private var clean: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: GMSpacing.s) {
            ScrollViewReader { reader in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        Text("Retrouvez-vous dans un lieu public et vérifiez le jeu sur place.").font(GMFont.minimum).foregroundColor(GMColor.textSecondary)
                        ForEach(messages) { message in
                            let mine = message.senderId == session.me?.id
                            Text(message.body).padding(12).foregroundColor(mine ? .white : GMColor.brandSlate).background(mine ? GMColor.action : GMColor.actionSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 16)).frame(maxWidth: .infinity, alignment: mine ? .trailing : .leading).id(message.id)
                        }
                    }.padding(GMSpacing.m)
                }.onChange(of: messages.last?.id) { last in if let last { withAnimation { reader.scrollTo(last, anchor: .bottom) } } }
            }
            if let note { Text(note).font(GMFont.secondary).foregroundColor(GMColor.favorite) }
            HStack {
                TextField("Écrire un message…", text: $text, axis: .vertical).lineLimit(1...4).padding(12).gmCard()
                Button { Task { await send() } } label: { Image(systemName: "paperplane.fill").foregroundColor(.white).padding(14).background(GMColor.action).clipShape(Circle()) }
                    .accessibilityLabel("Envoyer").disabled(clean.isEmpty || clean.count > 2000 || sending)
            }.padding([.horizontal, .bottom], GMSpacing.m)
        }
        .background(GMColor.background.ignoresSafeArea()).navigationTitle(match.pseudo).navigationBarTitleDisplayMode(.inline)
        .toolbar { Menu { Button("Signaler") { reporting = true }; Button("Bloquer", role: .destructive) { blocking = true } } label: { Image(systemName: "ellipsis.circle").accessibilityLabel("Plus") } }
        .confirmationDialog("Pourquoi signaler \(match.pseudo) ?", isPresented: $reporting, titleVisibility: .visible) {
            ForEach(["Insultes ou menaces", "Arnaque", "Autre problème"], id: \.self) { reason in
                Button(reason) { act { try await PixolienAPI.shared.report(gamer: match.gamerId, reason: reason); note = "Merci, le signalement est envoyé." } }
            }
        }
        .confirmationDialog("Vous ne pourrez plus vous voir ni vous écrire.", isPresented: $blocking, titleVisibility: .visible) {
            Button("Bloquer \(match.pseudo)", role: .destructive) { act { try await PixolienAPI.shared.block(match.gamerId); dismiss() } }
        }
        // Nouveaux messages toutes les 4 secondes tant que l'écran est ouvert.
        .task { while !Task.isCancelled { await load(); try? await Task.sleep(nanoseconds: 4_000_000_000) } }
    }
    private func add(_ news: [APIMessage]) { let known = Set(messages.map(\.id)); messages = (messages + news.filter { !known.contains($0.id) }).sorted { $0.id < $1.id } }
    private func load() async {
        do { add(try await PixolienAPI.shared.messages(match.id, after: messages.last?.id ?? 0)) } catch { note = session.explain(error) ?? note }
    }
    private func send() async {
        let body = clean; sending = true
        defer { sending = false }
        do {
            // On relit d'abord : un message arrivé entre-temps garde sa place.
            await load()
            add([try await PixolienAPI.shared.sendMessage(body, to: match.id)]); text = ""; note = nil
        } catch { note = session.explain(error) }
    }
    private func act(_ work: @escaping () async throws -> Void) { Task { do { try await work() } catch { note = session.explain(error) } } }
}

struct LiveProfile: View {
    @EnvironmentObject private var session: AppSession
    @State private var console = pixolienConsoles[0]
    @State private var city = ""
    @State private var bio = ""
    @State private var password = ""
    @State private var listings: [Listing] = []
    @State private var note: String?
    @State private var deleting = false

    var body: some View {
        NavigationStack {
            Form {
                if let note { Text(note) }
                Section(session.me?.pseudo ?? "") {
                    Picker("Console", selection: $console) { ForEach(pixolienConsoles, id: \.self) { Text($0) } }
                    TextField("Ville", text: $city)
                    TextField("Présente-toi en quelques mots", text: $bio, axis: .vertical).lineLimit(2...5)
                    Button("Enregistrer") { act { session.update(try await PixolienAPI.shared.updateProfile(console: console, city: city, bio: bio)); note = "Profil enregistré." } }
                        .disabled(city.trimmingCharacters(in: .whitespaces).isEmpty || bio.count > 500)
                }
                Section("Mes annonces") {
                    if listings.isEmpty { Text("Aucune annonce.").foregroundColor(GMColor.textSecondary) }
                    ForEach(listings) { Text("\($0.title) · \($0.priceLabel)") }
                        .onDelete { rows in let gone = rows.map { listings[$0].id }; act { for id in gone { try await PixolienAPI.shared.deleteListing(id) }; listings = try await PixolienAPI.shared.myListings() } }
                }
                Section { Button("Se déconnecter") { Task { await session.logout() } } }
                SocialLinks().listRowBackground(Color.clear)
                Section("Supprimer mon compte") {
                    SecureField("Ton mot de passe", text: $password)
                    Button("Supprimer définitivement", role: .destructive) { deleting = true }.disabled(password.isEmpty)
                }
            }
            .navigationTitle("Profil")
            .onAppear {
                if let me = session.me { console = me.console; city = me.city; bio = me.bio }
                act { listings = try await PixolienAPI.shared.myListings() }
            }
            .confirmationDialog("Ton profil, tes annonces, tes matchs et tes messages seront effacés.", isPresented: $deleting, titleVisibility: .visible) {
                Button("Supprimer mon compte", role: .destructive) { act { try await PixolienAPI.shared.deleteAccount(password: password); session.close() } }
            }
        }
    }
    private func act(_ work: @escaping () async throws -> Void) { Task { do { try await work() } catch { note = session.explain(error) } } }
}
