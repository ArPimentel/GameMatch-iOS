# GameMatch-iOS — GameMatch (prototype iOS SwiftUI)

Prototype d'application iOS réalisé en mars 2023 (projet d'apprentissage, en équipe) autour des jeux vidéo : **vente, location et échange** de jeux et consoles entre utilisateurs, avec profils et messagerie.

> État honnête : les images d'origine sont absentes du dépôt. Un catalogue `mcSwiftUI/Assets.xcassets` fournit désormais des placeholders SVG étiquetés pour chaque nom référencé (aucune fausse photo), ainsi que les couleurs `azul`, `azulOscuro`, `gray` et `AccentColor`. Les sources Swift restent à la racine alors que le projet Xcode les attend dans le groupe `mcSwiftUI/` ; les playgrounds, la police Poiret One et `CustomFonts-Info.plist` restent absents. La compilation Xcode n'a pas été vérifiée ici.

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

## Assets placeholder

Images référencées couvertes par un placeholder SVG étiqueté : `j1`, `j2`, `j3`, `j4`, `j5`, `j6`, `j7`, `j8`, `j9`, `j10`, `j11`, `j12`, `j13`, `j14`, `j15`, `j16`, `j17`, `j18`, `j19`, `j20`, `j21`, `j22`, `c1`, `c2`, `c3`, `c4`, `c5`, `c6`, `c7`, `c8`, `c9`, `c10`, `c11`, `god`, `howarts`, `fond`, `ACNH`, `just_dance`, `sims`, `minecraft`, `cyberpunk`, `assassins_creed`, `cardi_b`, `chelsea`, `maduro`, `logo_petit`, `manette_favoris`, `logo`, `MK8`, `GTA`, `zelda`, `onizuka`, `jean_bon`, `itachi`, `yahiko`.

## Limites connues

- Données d'exemple uniquement, aucun appel réseau ni base de données.
- Assets manquants dans le dépôt (voir l'encadré en haut).
- Fichiers d'état Xcode personnels (`xcuserdata/`) et `.DS_Store` encore présents dans l'historique ; le nouveau `.gitignore` évite d'en ajouter d'autres.
