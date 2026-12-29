# Pixolien — iOS

![Logo Pixolien](docs/pixolien-logo.svg)

**Pixolien** (pixel + lien) — prototype iOS SwiftUI (mars 2023, projet d'apprentissage en équipe) : **pas une boutique, une communauté de gamers qui vendent, louent, achètent et échangent leurs jeux entre eux** — swipe, match, discussion, puis rendez-vous près de chez soi. Bêta gratuite à Lille d’abord. Profils, matchs et messagerie de démonstration.

## Direction A (DesignSystem)

Les vues utilisent les composants de `mcSwiftUI/DesignSystem.swift` : `gmCard()`, `GMChip`, `GMPrimaryButton`, `GMSectionHeader`, `GMPriceBadge`, `GMProductCard`, `GMGamerCard` — Accueil, Recherche, Inscription, Publier (vente/location/échange), Messages, Profil et ProfilsMatch.

## Maquettes

![Accueil](docs/maquettes/accueil-direction-a.png)
![Recherche](docs/maquettes/recherche-direction-a.png)
![Profil](docs/maquettes/profil-direction-a.png)

Maquettes de référence, pas des captures du simulateur.

## Lancer

Ouvrir `mcSwiftUI.xcodeproj` dans Xcode, choisir un simulateur iPhone, Run. Aucun compte, aucun réseau, aucune donnée réelle : tout est en dur dans le code.

## État honnête

- Les images définitives sont absentes : `Assets.xcassets` contient des placeholders SVG étiquetés pour chaque nom référencé. À remplacer par les visuels finaux.
- Compilation Xcode **non vérifiée** lors de la finition Direction A (pas d'environnement Xcode) : à confirmer au premier Run, puis corriger les éventuelles erreurs du compilateur.
- Messagerie et publication sont des démonstrations locales, sans backend.
