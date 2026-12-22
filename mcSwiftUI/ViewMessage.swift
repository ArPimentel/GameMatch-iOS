// ViewMessage.swift — GameMatch (Direction A)
import SwiftUI

struct ChatMessage: Identifiable {
    let id = UUID()
    let texte: String
    let deMoi: Bool
}

struct ViewMessage: View {
    @State private var messageText = ""
    @State private var messages = [ChatMessage(texte: "Salut ! Ton jeu est toujours disponible ?", deMoi: false)]
    var body: some View {
        VStack(spacing: 12) {
            GMSectionHeader(title: "Messages", subtitle: "Conversation de démonstration, sans envoi réseau")
            HStack(spacing: 8) { GMChip(text: "Vente", selected: true); GMChip(text: "Remise en main propre") }
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(messages) { message in
                        HStack {
                            if message.deMoi { Spacer() }
                            Text(message.texte).padding(12)
                                .foregroundStyle(message.deMoi ? Color.white : GMColor.brandSlate)
                                .background(message.deMoi ? GMColor.accent : GMColor.actionSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                            if !message.deMoi { Spacer() }
                        }
                    }
                }
            }
            HStack(spacing: 10) {
                TextField("Écrire un message…", text: $messageText).gmCard()
                Button { envoyer() } label: { Image(systemName: "paperplane.fill").foregroundStyle(.white).padding(14).background(GMColor.accent).clipShape(Circle()) }
                    .accessibilityLabel("Envoyer")
            }
        }.padding(16).background(GMColor.background.ignoresSafeArea())
    }
    private func envoyer() {
        let texte = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !texte.isEmpty else { return }
        messages.append(ChatMessage(texte: texte, deMoi: true))
        messageText = ""
        messages.append(ChatMessage(texte: getBotReponse(message: texte), deMoi: false))
    }
}

struct ViewMessage_Previews: PreviewProvider { static var previews: some View { ViewMessage() } }
