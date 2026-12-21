# appiOs — GameMatch (prototype iOS SwiftUI)

Prototype d'application iOS réalisé en mars 2023 (projet d'apprentissage, en équipe) autour des jeux vidéo : **vente, location et échange** de jeux et consoles entre utilisateurs, avec profils et messagerie.

> État honnête : c'est un prototype d'interface avec des données d'exemple codées en dur (aucun backend, aucune persistance). En l'état du dépôt, le projet **ne compile probablement pas tel quel** : le catalogue d'assets (`Assets.xcassets`, images `j1`…, couleurs `azul`, `azulOscuro`, logo, fond) et les playgrounds référencés dans le projet Xcode sont absents du dépôt, et les fichiers Swift sont à la racine alors que le groupe Xcode attend un dossier `mcSwiftUI/` (présent mais vide). Il faut restaurer les assets et replacer les sources dans le groupe pour relancer le projet.

## Fonctionnalités présentes dans le code

- Écran d'inscription / connexion (interface seulement, aucune authentification réelle).
- Accueil avec trois carrousels horizontaux : Vente, Location, Échange (`Accueil.swift`, `Caroussel.swift`).
- Recherche par plateforme : PS5, PS4, Xbox, Nintendo Switch, PC, accessoires (`Recherche.swift`, `Article.swift`).
- Formulaires de mise en vente, de location et d'échange : type de produit, état, prix, dates (`PageVente.swift`, `PageLocation.swift`, `PageEchanger.swift`).
- Profils utilisateurs, profils « match », notation et messagerie avec réponses automatiques d'exemple (`Profil.swift`, `ProfilsMatch.swift`, `ViewMessage.swift`, `Messages.swift`).
- Navigation par onglets via `ViewRouter` (`ContenView.swift`, `StructTabBar.swift`).
- Police personnalisée Poiret One (`PoiretOne-Regular.ttf`, `CustomFonts-Info.plist`).

## Stack

- Swift 5, SwiftUI
- Xcode, cible iOS 16.0 / 16.2 (selon configuration), bundle `com.arturo.mcSwiftUI`

## Lancer le projet

Prérequis : un Mac avec Xcode (le projet ne peut pas être compilé sous Linux/Windows).

1. Ouvrir `mcSwiftUI.xcodeproj` dans Xcode.
2. Restaurer le catalogue d'assets manquant (images et couleurs citées ci-dessus) et vérifier que les fichiers `.swift` de la racine sont bien rattachés à la cible `mcSwiftUI`.
3. Choisir un simulateur iPhone sous iOS 16+ et lancer (⌘R).

## Structure

```text
.
├── mcSwiftUI.xcodeproj/     # projet Xcode (schéma mcSwiftUI)
├── mcSwiftUI/               # dossier de groupe attendu par Xcode (vide dans le dépôt)
├── mcSwiftUIApp.swift       # point d'entrée @main
├── ContenView.swift         # vue racine, navigation par onglets
├── Accueil.swift            # accueil, carrousels Vente / Location / Échange
├── Caroussel.swift          # composant carrousel horizontal
├── Recherche.swift          # recherche par plateforme
├── Article.swift            # modèle des plateformes
├── Jeux.swift               # modèle Jeux + données d'exemple
├── PageVente.swift          # formulaire de vente
├── PageLocation.swift       # formulaire de location
├── PageEchanger.swift       # formulaire d'échange
├── Inscription.swift        # écran d'inscription
├── Profil.swift             # profil utilisateur
├── ProfilsMatch.swift       # profils proposés en match
├── ViewMessage.swift        # écran de messagerie
├── Messages.swift           # réponses automatiques d'exemple
├── ViewRouter.swift         # état de navigation
└── PoiretOne-Regular.ttf    # police personnalisée
```

## Limites connues

- Données d'exemple uniquement, aucun appel réseau ni base de données.
- Assets manquants dans le dépôt (voir l'encadré en haut).
- Fichiers d'état Xcode personnels (`xcuserdata/`) et `.DS_Store` encore présents dans l'historique ; le nouveau `.gitignore` évite d'en ajouter d'autres.
