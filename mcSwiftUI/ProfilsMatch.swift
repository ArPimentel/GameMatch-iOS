import SwiftUI
import MapKit
import CoreLocation

struct GamersView: View {
    @EnvironmentObject var store: GameMatchStore
    @State private var showMap = false
    @State private var selectedGamer: Gamer?
    @State private var dragOffset: CGSize = .zero
    @State private var matchMessage = ""

    private var deck: [Gamer] {
        store.gamers.filter {
            !store.blockedGamerIDs.contains($0.id)
                && !store.passedGamerIDs.contains($0.id)
                && !store.matchedGamerIDs.contains($0.id)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Gamers à proximité")
                            .font(.title2.bold())
                        Text("Swipe à droite pour matcher, à gauche pour passer.")
                            .font(.subheadline)
                            .foregroundColor(GMColor.textSecondary)
                    }
                    Spacer()
                    Button {
                        showMap = true
                    } label: {
                        Image(systemName: "map.fill")
                            .foregroundColor(.white)
                            .frame(width: 46, height: 46)
                            .background(GMColor.violet)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Carte des gamers")
                }

                if !matchMessage.isEmpty {
                    Text(matchMessage)
                        .fontWeight(.semibold)
                        .foregroundColor(GMColor.cyan)
                }

                if let gamer = deck.first {
                    swipeCard(gamer)
                    HStack(spacing: 18) {
                        Button {
                            store.swipeLeft(gamer)
                            dragOffset = .zero
                        } label: {
                            Image(systemName: "xmark")
                                .font(.title2.bold())
                                .frame(width: 60, height: 60)
                                .background(GMColor.surface)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(GMColor.border))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Passer")
                        Button {
                            like(gamer)
                        } label: {
                            Image(systemName: "heart.fill")
                                .font(.title2.bold())
                                .foregroundColor(.white)
                                .frame(width: 68, height: 68)
                                .background(LinearGradient(colors: [GMColor.violet, GMColor.cyan],
                                                           startPoint: .topLeading,
                                                           endPoint: .bottomTrailing))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Matcher")
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    VStack(spacing: 10) {
                        MegaDrivePad(width: 120)
                        Text("Plus de gamers à découvrir pour l'instant.")
                            .foregroundColor(GMColor.textSecondary)
                        Button("Revoir les profils passés") {
                            store.passedGamerIDs = []
                        }
                        .foregroundColor(GMColor.cyan)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
                }

                matchedSection
                allGamersSection
            }
            .padding(18)
        }
        .sheet(isPresented: $showMap) {
            GamersMapView()
                .environmentObject(store)
        }
        .sheet(item: $selectedGamer) { gamer in
            GamerDetailView(gamer: gamer)
                .environmentObject(store)
        }
    }

    // Avant le match : détails limités, pas de carte précise.
    private func swipeCard(_ gamer: Gamer) -> some View {
        VStack(spacing: 14) {
            Text(gamer.emoji)
                .font(.system(size: 74))
                .frame(width: 128, height: 128)
                .background(LinearGradient(colors: [GMColor.violet.opacity(0.8), GMColor.cyan.opacity(0.5)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(Circle())
            HStack {
                Text(gamer.pseudo).font(.title3.bold())
                RatingLabel(rating: gamer.rating)
            }
            Text("\(gamer.city) · à environ \(String(format: "%.1f", gamer.distanceKm).replacingOccurrences(of: ".", with: ",")) km")
                .foregroundColor(GMColor.textSecondary)
            Text("\(gamer.gamesCount) jeux")
                .font(.subheadline)
                .foregroundColor(GMColor.cyan)
            Text("Les détails et la carte se débloquent après validation mutuelle.")
                .font(.caption)
                .foregroundColor(GMColor.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .gmCard()
        .offset(x: dragOffset.width)
        .rotationEffect(.degrees(Double(dragOffset.width / 18)))
        .gesture(
            DragGesture()
                .onChanged { dragOffset = $0.translation }
                .onEnded { value in
                    if value.translation.width > 90 {
                        like(gamer)
                    } else if value.translation.width < -90 {
                        store.swipeLeft(gamer)
                    }
                    dragOffset = .zero
                }
        )
    }

    private func like(_ gamer: Gamer) {
        if store.swipeRight(gamer) {
            matchMessage = "Match avec \(gamer.pseudo) ! Détails et carte débloqués."
        } else {
            matchMessage = "Demande envoyée à \(gamer.pseudo), en attente de sa validation."
            store.passedGamerIDs.insert(gamer.id)
        }
        dragOffset = .zero
    }

    private var matchedSection: some View {
        let matched = store.gamers.filter { store.matchedGamerIDs.contains($0.id) }
        return Group {
            if !matched.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Tes matchs").font(.headline)
                    ForEach(matched) { gamer in
                        gamerRow(gamer, unlocked: true)
                    }
                }
            }
        }
    }

    private var allGamersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tous les gamers").font(.headline)
            ForEach(store.gamers.filter { !store.blockedGamerIDs.contains($0.id) }) { gamer in
                gamerRow(gamer, unlocked: store.matchedGamerIDs.contains(gamer.id))
            }
        }
    }

    private func gamerRow(_ gamer: Gamer, unlocked: Bool) -> some View {
        Button {
            selectedGamer = gamer
        } label: {
            HStack(spacing: 14) {
                Text(gamer.emoji)
                    .font(.system(size: 30))
                    .frame(width: 54, height: 54)
                    .background(GMColor.surfaceLight)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(gamer.pseudo).font(.headline)
                        RatingLabel(rating: gamer.rating)
                        if store.favoriteGamerIDs.contains(gamer.id) {
                            Image(systemName: "heart.fill").foregroundColor(.pink)
                        }
                    }
                    Text(unlocked ? "\(gamer.city) · \(gamer.bio)" : "\(gamer.city) · détails après match")
                        .font(.caption)
                        .foregroundColor(GMColor.textSecondary)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(GMColor.textSecondary)
            }
            .padding(14)
            .gmCard()
        }
        .buttonStyle(.plain)
    }
}

struct GamerDetailView: View {
    @EnvironmentObject var store: GameMatchStore
    let gamer: Gamer
    @Environment(\.dismiss) var dismiss
    @State private var showReport = false
    @State private var showMap = false
    @State private var confirmBlock = false
    @State private var messageSent = false

    private var unlocked: Bool { store.matchedGamerIDs.contains(gamer.id) }

    var body: some View {
        NavigationStack {
            ZStack {
                GMColor.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        Text(gamer.emoji)
                            .font(.system(size: 64))
                            .frame(width: 116, height: 116)
                            .background(GMColor.surfaceLight)
                            .clipShape(Circle())
                        VStack(spacing: 4) {
                            HStack {
                                Text(gamer.pseudo).font(.title2.bold())
                                RatingLabel(rating: gamer.rating)
                            }
                            Text("\(gamer.city) · à environ \(String(format: "%.1f", gamer.distanceKm).replacingOccurrences(of: ".", with: ",")) km")
                                .foregroundColor(GMColor.textSecondary)
                        }

                        if unlocked {
                            Text(gamer.bio)
                                .multilineTextAlignment(.center)
                                .foregroundColor(GMColor.textSecondary)
                            Text("\(gamer.gamesCount) jeux dans sa bibliothèque")
                                .foregroundColor(GMColor.cyan)
                            Button {
                                showMap = true
                            } label: {
                                Label("Voir la zone sur la carte", systemImage: "map.fill")
                            }
                            .foregroundColor(GMColor.cyan)
                        } else {
                            Text("Détails limités avant le match. Swipe à droite : si \(gamer.pseudo) valide aussi, sa bio, ses jeux et la carte de sa zone se débloquent.")
                                .multilineTextAlignment(.center)
                                .foregroundColor(GMColor.textSecondary)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Ta note (modifiable)").font(.headline)
                            StarRating(rating: Binding(
                                get: { store.myGamerRatings[gamer.id] ?? 0 },
                                set: { store.myGamerRatings[gamer.id] = $0 }
                            ), size: 26)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .gmCard()

                        GMPrimaryButton(title: "Écrire un message", systemImage: "message.fill") {
                            writeMessage()
                        }
                        if messageSent {
                            Text("Conversation ouverte dans l'onglet Messages.")
                                .font(.caption)
                                .foregroundColor(GMColor.cyan)
                        }

                        VStack(spacing: 0) {
                            actionRow(store.favoriteGamerIDs.contains(gamer.id)
                                      ? "Retirer des favoris" : "Ajouter aux favoris",
                                      icon: "heart.fill", color: .pink) {
                                store.toggleFavoriteGamer(gamer)
                            }
                            Divider().background(GMColor.border)
                            actionRow("Signaler ce gamer", icon: "flag.fill", color: .orange) {
                                showReport = true
                            }
                            Divider().background(GMColor.border)
                            actionRow("Bloquer ce gamer", icon: "hand.raised.fill", color: .red) {
                                confirmBlock = true
                            }
                        }
                        .gmCard()
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Profil gamer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
            .sheet(isPresented: $showReport) {
                ReportView(subject: gamer.pseudo)
                    .environmentObject(store)
            }
            .sheet(isPresented: $showMap) {
                GamersMapView(focus: gamer)
                    .environmentObject(store)
            }
            .confirmationDialog("Bloquer \(gamer.pseudo) ?",
                                isPresented: $confirmBlock, titleVisibility: .visible) {
                Button("Bloquer", role: .destructive) {
                    store.blockGamer(gamer)
                    dismiss()
                }
                Button("Annuler", role: .cancel) {}
            } message: {
                Text("Il ne pourra plus te voir ni t'écrire. Tu peux débloquer dans Paramètres.")
            }
        }
        .preferredColorScheme(.dark)
    }

    private func actionRow(_ title: String, icon: String, color: Color,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon).foregroundColor(color)
                Text(title).foregroundColor(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(GMColor.textSecondary)
            }
            .padding(16)
        }
        .buttonStyle(.plain)
    }

    private func writeMessage() {
        if !store.conversations.contains(where: { $0.gamer == gamer.pseudo }) {
            store.conversations.insert(
                Conversation(gamer: gamer.pseudo, emoji: gamer.emoji, unread: 0,
                             messages: [ChatMessage(text: "Salut !", fromMe: true)]), at: 0)
        }
        messageSent = true
    }
}

// Carte Apple MapKit : zone approximative seulement,
// jamais une adresse exacte publique.
struct GamersMapView: View {
    @EnvironmentObject var store: GameMatchStore
    var focus: Gamer? = nil
    @Environment(\.dismiss) var dismiss
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 50.6292, longitude: 3.0573),
        span: MKCoordinateSpan(latitudeDelta: 0.09, longitudeDelta: 0.12))
    @State private var meetingPoint = "Lille centre"
    @State private var locationMessage = ""
    private let locationManager = CLLocationManager()

    private var visibleGamers: [Gamer] {
        store.gamers.filter {
            !store.blockedGamerIDs.contains($0.id)
                && (focus == nil || $0.id == focus?.id)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GMColor.background.ignoresSafeArea()
                VStack(spacing: 14) {
                    Map(coordinateRegion: $region, annotationItems: visibleGamers) { gamer in
                        MapAnnotation(coordinate: CLLocationCoordinate2D(
                            latitude: gamer.latitude, longitude: gamer.longitude)) {
                            VStack(spacing: 2) {
                                Text(gamer.emoji)
                                    .font(.system(size: 22))
                                    .padding(8)
                                    .background(GMColor.violet)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(GMColor.cyan, lineWidth: 2))
                                Text("\(gamer.pseudo) · \(String(format: "%.1f", gamer.distanceKm).replacingOccurrences(of: ".", with: ",")) km")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.black.opacity(0.65))
                                    .cornerRadius(6)
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .frame(height: 380)
                    .cornerRadius(18)
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(GMColor.violet, lineWidth: 2))

                    Text("Zones approximatives par ville. Ton adresse exacte n'est jamais publique.")
                        .font(.caption)
                        .foregroundColor(GMColor.textSecondary)
                        .multilineTextAlignment(.center)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Point de rencontre choisi ensemble").font(.headline)
                        Picker("Point de rencontre", selection: $meetingPoint) {
                            ForEach(["Lille centre", "Euralille", "Gare Lille Flandres", "Place de la République"], id: \.self) {
                                Text($0).tag($0)
                            }
                        }
                        .pickerStyle(.segmented)
                        Button("Autoriser ma position sur l'iPhone") {
                            locationManager.requestWhenInUseAuthorization()
                            locationMessage = "Permission demandée à iOS. Ta position sert seulement à calculer la distance en km."
                        }
                        .foregroundColor(GMColor.cyan)
                        if !locationMessage.isEmpty {
                            Text(locationMessage)
                                .font(.caption)
                                .foregroundColor(GMColor.textSecondary)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .gmCard()

                    if !store.matchTraces.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Trace privée de tes matchs").font(.headline)
                            Text("Horodatée, visible par toi seul, utile en cas de souci ou de litige.")
                                .font(.caption)
                                .foregroundColor(GMColor.textSecondary)
                            ForEach(store.matchTraces) { trace in
                                HStack {
                                    Text(trace.gamer)
                                    Spacer()
                                    Text(trace.date, style: .date)
                                    Text(trace.date, style: .time)
                                }
                                .font(.caption)
                                .foregroundColor(GMColor.textSecondary)
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .gmCard()
                    }
                    Spacer()
                }
                .padding(18)
            }
            .navigationTitle("Carte des gamers")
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
