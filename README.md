# GameMatch-iOS — GameMatch (prototype iOS SwiftUI)

Prototype d'application iOS réalisé en mars 2023 (projet d'apprentissage, en équipe) autour des jeux vidéo : **vente, location et échange** de jeux et consoles entre utilisateurs, avec profils et messagerie.

> État honnête : les images d'origine sont absentes du dépôt. Un catalogue `mcSwiftUI/Assets.xcassets` fournit désormais des placeholders SVG étiquetés pour chaque nom référencé (aucune fausse photo), ainsi que les couleurs `azul`, `azulOscuro`, `gray` et `AccentColor`. Les sources Swift sont dans `mcSwiftUI/`, comme l’attend le projet Xcode ; les playgrounds `MyPlayground.playground` et `MyPlayground.test.playground`, référencés par le projet, sont présents dans `mcSwiftUI/` ; l’icône `AppIcon-1024.png` (1024×1024) remplit l’emplacement AppIcon ; la police Poiret One et `CustomFonts-Info.plist`, présents à la racine, sont référencés par le projet. La compilation Xcode n'a pas été vérifiée ici.

## Fonctionnalités présentes dans le code

- Écran d'inscription / connexion (interface seulement, aucune authentification réelle).
- Accueil avec carrousel de jeux et articles à la une.
- Pages de vente, location et échange de jeux (`PageVente.swift`, `PageLocation.swift`, `PageEchanger.swift`).
- Recherche d'articles (`Recherche.swift`, `Articles.swift`).
- Profils de joueurs et mise en relation « match » (`Profil.swift`, `ProfilsMatch.swift`).
- Messagerie (`Messages.swift`, `ViewMessage.swift`).
- Navigation par onglets (`StructTabBar.swift`, `ViewRouter.swift`).

## Stack

- Swift / SwiftUI, Xcode 14.2 (projet `mcSwiftUI.xcodeproj`).
- Police personnalisée Poiret One (`PoiretOne-Regular.ttf` à la racine, référencée dans le projet avec le chemin `../PoiretOne-Regular.ttf`), `CustomFonts-Info.plist` présent à la racine.

## Lancer le projet

1. Ouvrir `mcSwiftUI.xcodeproj` dans Xcode.
2. Les placeholders du catalogue d'assets couvrent chaque image référencée par son nom ; les fichiers `.swift` sont dans `mcSwiftUI/` et rattachés à la cible `mcSwiftUI`, puis remplacer les placeholders par les visuels définitifs avant publication.
3. Lancer sur un simulateur iOS.

## Structure du dépôt

```
├── mcSwiftUI.xcodeproj/       # projet Xcode
├── mcSwiftUI/                 # sources SwiftUI (19 fichiers *.swift)
│   ├── Assets.xcassets/        # placeholders + AppIcon-1024.png
│   ├── MyPlayground.playground/      # essais
│   ├── MyPlayground.test.playground/ # essais
│   └── Preview Content/        # Preview Assets.xcassets
├── PoiretOne-Regular.ttf      # police personnalisée (racine)
└── CustomFonts-Info.plist     # déclaration de la police (racine)
```

## Assets placeholder

Images référencées couvertes par un placeholder SVG étiqueté : `j1`, `j2`, `j3`, `j4`, `j5`, `j6`, `j7`, `j8`, `j9`, `j10`, `j11`, `j12`, `j13`, `j14`, `j15`, `j16`, `j17`, `j18`, `j19`, `j20`, `j21`, `j22`, `c1`, `c2`, `c3`, `c4`, `c5`, `c6`, `c7`, `c8`, `c9`, `c10`, `c11`, `god`, `howarts`, `fond`, `ACNH`, `just_dance`, `sims`, `minecraft`, `cyberpunk`, `assassins_creed`, `cardi_b`, `chelsea`, `maduro`, `logo_petit`, `manette_favoris`, `logo`, `MK8`, `GTA`, `zelda`, `onizuka`, `jean_bon`, `itachi`, `yahiko`.

Couleurs créées dans le catalogue : `azul`, `azulOscuro`, `gray` et `AccentColor`. L'emplacement `AppIcon` (1024×1024) est rempli par `AppIcon-1024.png`, et `Preview Assets.xcassets` est un catalogue de prévisualisation vide.

## Limites connues

- Assets : placeholders SVG étiquetés à la place des visuels d'origine ; icône d'app et playgrounds présents, visuels définitifs à fournir.
- Sources Swift et playgrounds dans `mcSwiftUI/`, conformément aux références du projet Xcode.
- Compilation Xcode non vérifiée ici.
- Prototype d'apprentissage : pas de backend, données en dur dans le code.
- Code et commentaires en français/espagnol, non nettoyés depuis 2023.
