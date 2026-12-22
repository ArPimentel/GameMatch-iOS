//
//  DesignSystem.swift
//  GameMatch — Direction A « clair rafraîchi » (validée par Arturo le 22/12/2026)
//  Tokens issus des maquettes Figma GameMatch V2 + mémoire esthétique de l'app
//  (ardoise de marque, Poiret One). Cyan = seule couleur d'action.
//

import SwiftUI

enum GMColor {
    static let background = Color(red: 0.965, green: 0.969, blue: 0.984) // #F6F7FB
    static let surface = Color.white
    static let brandSlate = Color(red: 0.275, green: 0.325, blue: 0.431) // #46536E
    static let brandSlateDark = Color(red: 0.200, green: 0.243, blue: 0.333) // #333E55
    static let action = Color(red: 0.031, green: 0.569, blue: 0.698) // #0891B2 cyan
    static let actionBright = Color(red: 0.133, green: 0.827, blue: 0.933) // #22D3EE
    static let actionSoft = Color(red: 0.878, green: 0.949, blue: 0.969) // #E0F2F7
    static let favorite = Color(red: 0.898, green: 0.282, blue: 0.302) // #E5484D favoris/alertes uniquement
    static let online = Color(red: 0.133, green: 0.627, blue: 0.420) // #22A06B en ligne/disponible
    static let star = Color(red: 0.961, green: 0.710, blue: 0.004) // #F5B301 étoiles uniquement
    static let textPrimary = Color(red: 0.110, green: 0.141, blue: 0.204) // #1C2434
    static let textSecondary = Color(red: 0.357, green: 0.396, blue: 0.467) // #5B6577
    static let border = Color(red: 0.890, green: 0.906, blue: 0.941) // #E3E7F0
}

enum GMSpacing {
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 16
    static let l: CGFloat = 24
    static let xl: CGFloat = 32
}

enum GMRadius {
    static let button: CGFloat = 12
    static let card: CGFloat = 16
    static let sheet: CGFloat = 24
}

enum GMFont {
    /// Poiret One : logo et grands titres seulement (police déjà embarquée).
    static func display(_ size: CGFloat = 28) -> Font { .custom("PoiretOne", size: size) }
    static let title = Font.system(size: 28, weight: .bold)
    static let section = Font.system(size: 20, weight: .semibold)
    static let body = Font.system(size: 16)
    static let secondary = Font.system(size: 14)
    static let minimum = Font.system(size: 12)
}

/// Carte blanche direction A : rayon 16, bordure claire, ombre douce homogène.
struct GMCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(GMColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: GMRadius.card, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: GMRadius.card, style: .continuous)
                .stroke(GMColor.border, lineWidth: 1))
            .shadow(color: GMColor.brandSlateDark.opacity(0.10), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func gmCard() -> some View { modifier(GMCard()) }
}

/// Chip filtre (Vente / Location / Échange, plateformes…). Cible tactile >= 44 pt.
struct GMChip: View {
    let title: String
    var isSelected: Bool = false
    var body: some View {
        Text(title)
            .font(GMFont.secondary.weight(.semibold))
            .foregroundColor(isSelected ? .white : GMColor.brandSlate)
            .padding(.horizontal, GMSpacing.m)
            .frame(minHeight: 44)
            .background(isSelected ? GMColor.action : GMColor.actionSoft)
            .clipShape(Capsule())
    }
}

/// Bouton principal cyan, pleine largeur, hauteur 52.
struct GMPrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: GMSpacing.s) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).font(GMFont.body.weight(.semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(GMColor.action)
            .clipShape(RoundedRectangle(cornerRadius: GMRadius.button, style: .continuous))
        }
    }
}

/// En-tête de section : titre ardoise, plus de titres rouges concurrents.
struct GMSectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var body: some View {
        HStack {
            Text(title).font(GMFont.section).foregroundColor(GMColor.textPrimary)
            Spacer()
            if let actionTitle {
                Text(actionTitle).font(GMFont.secondary.weight(.semibold)).foregroundColor(GMColor.action)
            }
        }
    }
}

/// Pastille prix cyan sur carte produit.
struct GMPriceBadge: View {
    let price: String
    var body: some View {
        Text(price)
            .font(GMFont.secondary.weight(.bold))
            .foregroundColor(.white)
            .padding(.horizontal, GMSpacing.s)
            .padding(.vertical, GMSpacing.xs)
            .background(GMColor.action)
            .clipShape(Capsule())
    }
}

/// Carte produit homogène : image 4:3, titre, plateforme/état, prix en pastille.
struct GMProductCard: View {
    let imageName: String
    let title: String
    let subtitle: String
    let price: String
    var body: some View {
        VStack(alignment: .leading, spacing: GMSpacing.s) {
            ZStack(alignment: .bottomLeading) {
                Image(imageName).resizable().scaledToFill()
                    .frame(height: 120).clipped()
                GMPriceBadge(price: price).padding(GMSpacing.s)
            }
            VStack(alignment: .leading, spacing: GMSpacing.xs) {
                Text(title).font(GMFont.body.weight(.semibold))
                    .foregroundColor(GMColor.textPrimary).lineLimit(1)
                Text(subtitle).font(GMFont.secondary)
                    .foregroundColor(GMColor.textSecondary).lineLimit(1)
            }
            .padding(.horizontal, GMSpacing.m)
            .padding(.bottom, GMSpacing.m)
        }
        .frame(width: 180)
        .gmCard()
    }
}

/// Carte gamer : avatar initiales (aucune photo de célébrité), note ambre, statut vert.
struct GMGamerCard: View {
    let initials: String
    let name: String
    let detail: String
    let rating: String
    var isOnline: Bool = false
    var body: some View {
        HStack(spacing: GMSpacing.m) {
            ZStack(alignment: .bottomTrailing) {
                Circle().fill(GMColor.brandSlate)
                    .frame(width: 52, height: 52)
                    .overlay(Text(initials).font(GMFont.body.weight(.bold)).foregroundColor(.white))
                if isOnline {
                    Circle().fill(GMColor.online).frame(width: 14, height: 14)
                        .overlay(Circle().stroke(Color.white, lineWidth: 2))
                }
            }
            VStack(alignment: .leading, spacing: GMSpacing.xs) {
                Text(name).font(GMFont.body.weight(.semibold)).foregroundColor(GMColor.textPrimary)
                Text(detail).font(GMFont.secondary).foregroundColor(GMColor.textSecondary)
            }
            Spacer()
            HStack(spacing: GMSpacing.xs) {
                Image(systemName: "star.fill").foregroundColor(GMColor.star)
                Text(rating).font(GMFont.secondary.weight(.semibold)).foregroundColor(GMColor.textPrimary)
            }
        }
        .padding(GMSpacing.m)
        .gmCard()
    }
}

struct DesignSystem_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: GMSpacing.m) {
            GMSectionHeader(title: "Jeux près de chez toi", actionTitle: "Tout voir")
            HStack { GMChip(title: "Vente", isSelected: true); GMChip(title: "Location"); GMChip(title: "Échange") }
            GMGamerCard(initials: "YP", name: "@Yahiko_Pain", detail: "Paris · 2 km", rating: "4,0", isOnline: true)
            GMPrimaryButton(title: "Publier un jeu", systemImage: "plus") {}
        }
        .padding(GMSpacing.m)
        .background(GMColor.background)
    }
}
