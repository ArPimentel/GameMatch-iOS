import SwiftUI

struct MessagesView: View {
    @EnvironmentObject var store: GameMatchStore
    @State private var selected: Conversation?
    @State private var toDelete: Conversation?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Messages")
                    .font(.title2.bold())
                Text("Appui long sur une conversation pour l'effacer ou la supprimer.")
                    .font(.caption)
                    .foregroundColor(GMColor.textSecondary)

                if store.conversations.isEmpty {
                    Text("Aucune conversation. Matche avec un gamer pour commencer.")
                        .foregroundColor(GMColor.textSecondary)
                        .padding(.top, 24)
                }

                ForEach(store.conversations) { conversation in
                    Button {
                        selected = conversation
                    } label: {
                        HStack(spacing: 14) {
                            Text(conversation.emoji)
                                .font(.system(size: 28))
                                .frame(width: 54, height: 54)
                                .background(GMColor.surfaceLight)
                                .clipShape(Circle())
                            VStack(alignment: .leading, spacing: 3) {
                                Text(conversation.gamer).font(.headline)
                                Text(conversation.messages.last?.text ?? "Conversation effacée")
                                    .font(.subheadline)
                                    .foregroundColor(GMColor.textSecondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            if conversation.unread > 0 {
                                Text("\(conversation.unread)")
                                    .font(.caption.bold())
                                    .foregroundColor(.black)
                                    .frame(width: 24, height: 24)
                                    .background(GMColor.cyan)
                                    .clipShape(Circle())
                            }
                        }
                        .padding(14)
                        .gmCard()
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            store.clearConversation(conversation.id)
                        } label: {
                            Label("Effacer la conversation", systemImage: "eraser.fill")
                        }
                        Button(role: .destructive) {
                            toDelete = conversation
                        } label: {
                            Label("Supprimer la conversation", systemImage: "trash.fill")
                        }
                    }
                }
            }
            .padding(18)
        }
        .sheet(item: $selected) { conversation in
            ConversationView(conversationID: conversation.id)
                .environmentObject(store)
        }
        .confirmationDialog("Supprimer cette conversation ?",
                            isPresented: Binding(get: { toDelete != nil },
                                                 set: { if !$0 { toDelete = nil } }),
                            titleVisibility: .visible) {
            Button("Supprimer", role: .destructive) {
                if let toDelete {
                    store.deleteConversation(toDelete.id)
                }
                toDelete = nil
            }
            Button("Annuler", role: .cancel) { toDelete = nil }
        } message: {
            Text("La conversation et ses messages seront supprimés de ton téléphone.")
        }
    }
}

struct ConversationView: View {
    @EnvironmentObject var store: GameMatchStore
    let conversationID: UUID
    @Environment(\.dismiss) var dismiss
    @State private var draft = ""
    @State private var editingMessage: ChatMessage?
    @State private var editedText = ""
    @State private var confirmClear = false
    @State private var confirmDelete = false

    private var conversation: Conversation? {
        store.conversations.first { $0.id == conversationID }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GMColor.background.ignoresSafeArea()
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(conversation?.messages ?? []) { message in
                                HStack {
                                    if message.fromMe { Spacer() }
                                    Text(message.text)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .foregroundColor(.white)
                                        .background(message.fromMe ? GMColor.violet : GMColor.surfaceLight)
                                        .cornerRadius(18)
                                        .contextMenu {
                                            if message.fromMe {
                                                Button {
                                                    editingMessage = message
                                                    editedText = message.text
                                                } label: {
                                                    Label("Modifier mon message", systemImage: "pencil")
                                                }
                                                Button(role: .destructive) {
                                                    store.deleteMessage(message.id, in: conversationID)
                                                } label: {
                                                    Label("Supprimer mon message", systemImage: "trash.fill")
                                                }
                                            }
                                        }
                                    if !message.fromMe { Spacer() }
                                }
                            }
                        }
                        .padding(18)
                    }

                    HStack(spacing: 10) {
                        TextField("Écris ton message", text: $draft)
                            .padding(.horizontal, 14)
                            .frame(height: 48)
                            .background(GMColor.surface)
                            .cornerRadius(24)
                            .overlay(Capsule().stroke(GMColor.border))
                        Button {
                            send()
                        } label: {
                            Image(systemName: "paperplane.fill")
                                .foregroundColor(.white)
                                .frame(width: 48, height: 48)
                                .background(GMColor.violet)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(14)
                }
            }
            .navigationTitle(conversation?.gamer ?? "Messages")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            confirmClear = true
                        } label: {
                            Label("Effacer la conversation", systemImage: "eraser.fill")
                        }
                        Button(role: .destructive) {
                            confirmDelete = true
                        } label: {
                            Label("Supprimer la conversation", systemImage: "trash.fill")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .alert("Modifier mon message",
                   isPresented: Binding(get: { editingMessage != nil },
                                        set: { if !$0 { editingMessage = nil } })) {
                TextField("Message", text: $editedText)
                Button("Enregistrer") {
                    if let editingMessage {
                        store.editMessage(editingMessage.id, newText: editedText, in: conversationID)
                    }
                    editingMessage = nil
                }
                Button("Annuler", role: .cancel) { editingMessage = nil }
            }
            .confirmationDialog("Effacer toute la conversation ?",
                                isPresented: $confirmClear, titleVisibility: .visible) {
                Button("Effacer", role: .destructive) {
                    store.clearConversation(conversationID)
                }
                Button("Annuler", role: .cancel) {}
            } message: {
                Text("Tous les messages seront effacés de ton téléphone.")
            }
            .confirmationDialog("Supprimer la conversation ?",
                                isPresented: $confirmDelete, titleVisibility: .visible) {
                Button("Supprimer", role: .destructive) {
                    store.deleteConversation(conversationID)
                    dismiss()
                }
                Button("Annuler", role: .cancel) {}
            } message: {
                Text("La conversation disparaîtra de ta liste de messages.")
            }
        }
        .preferredColorScheme(.dark)
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        store.sendMessage(text, in: conversationID)
        draft = ""
    }
}
