# Pixolien — iOS

![Logo Pixolien](docs/pixolien-logo.svg)

Je développe **Pixolien** en SwiftUI. Mon idée est simple : pas une boutique, mais une communauté de gamers qui vendent, louent, achètent et échangent leurs jeux entre eux. Tu swipes, tu matches, tu discutes, puis vous vous retrouvez près de chez toi. Je lance la bêta gratuite à Lille d’abord.

## Ce que je construis

Je reprends dans l’app les écrans que j’ai dessinés pour Pixolien : accueil, recherche, inscription, publication d’un jeu en vente, location ou échange, messages, profil et matchs.

## Écrans

![Accueil](docs/maquettes/gamematch-accueil-direction-a.png)
![Recherche](docs/maquettes/gamematch-recherche-direction-a.png)
![Profil](docs/maquettes/gamematch-profil-direction-a.png)

## Essayer le projet

Ouvre `mcSwiftUI.xcodeproj` dans Xcode, choisis un simulateur iPhone, puis lance le projet. « Voir la démo sans compte » montre des profils et des annonces d’exemple.

Pour de vrais comptes, l’app utilise le serveur en ligne sur Render. Après une pause, sa première réponse peut prendre une minute. Pour travailler avec un serveur local, voir [backend/README.md](backend/README.md). L’adresse se règle dans `CustomFonts-Info.plist`, clé `PixolienAPIURL`. Les liens Instagram et Facebook se règlent au même endroit et restent cachés tant qu’ils sont vides.
