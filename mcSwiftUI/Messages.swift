// Messages.swift — GameMatch
import Foundation

/// Réponse automatique de démonstration (aucun envoi réseau).
func getBotReponse(message: String) -> String {
    let texte = message.lowercased()
    if texte.contains("bonjour") || texte.contains("salut") { return "Salut ! Tu cherches un jeu en vente, en location ou en échange ?" }
    if texte.contains("au revoir") { return "À bientôt, bon jeu !" }
    if texte.contains("comment vas-tu") || texte.contains("ça va") { return "Je vais bien, merci ! Et toi ?" }
    if texte.contains("prix") { return "Le prix est indiqué sur la carte du jeu." }
    return "Bien reçu, je te réponds dès que possible."
}
