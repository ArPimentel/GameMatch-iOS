# Pixolien, l'API

Le serveur de l'app iPhone : comptes, annonces, swipe, matchs et messages.
Java 21, Spring Boot 4.2, PostgreSQL et Flyway. Pas de paiement ni de caution
dans cette première version.

## Démarrer

Il faut Java 21, Maven et PostgreSQL avec une base `pixolien`.

```bash
DB_USERNAME=pixolien DB_PASSWORD=... mvn spring-boot:run   # http://localhost:3000/health
```

## Les chemins

Tout demande `Authorization: Bearer <jeton>`, sauf ceux marqués « public ».

| Méthode | Chemin | Rôle |
| --- | --- | --- |
| GET | `/health` | état du serveur (public) |
| POST | `/beta` | formulaire bêta du site (public) |
| GET | `/beta` | liste des inscrits ; mot de passe : `BETA_ADMIN_KEY` |
| POST | `/auth/register`, `/auth/login` | inscription, connexion (public) |
| POST | `/auth/forgot`, `/auth/reset` | mot de passe oublié : recevoir un code, puis le changer (public) |
| POST | `/auth/verify`, `/auth/verify/resend` | confirmer son e-mail, renvoyer le code |
| POST | `/auth/logout` | déconnexion |
| GET, PUT | `/me` | lire, modifier son profil |
| POST | `/me/delete` | supprimer son compte et tout son contenu |
| GET | `/listings?kind=&console=&q=&page=` | chercher des annonces |
| GET | `/listings/mine` | ses annonces |
| POST | `/listings` | publier : `SALE`, `RENTAL` ou `EXCHANGE` |
| DELETE | `/listings/{id}` | supprimer son annonce |
| POST | `/listings/{id}/photo` | ajouter une photo, 5 Mo au plus |
| GET | `/listings/{id}/photo` | voir la photo (public) |
| GET | `/gamers/suggestions` | gamers à découvrir, même ville d'abord |
| POST | `/swipes` | aimer ou passer ; deux likes font un match |
| GET | `/matches` | ses matchs |
| GET, POST | `/matches/{id}/messages` | lire (`?after=`), écrire |
| POST | `/gamers/{id}/block` | bloquer |
| POST | `/reports` | signaler un gamer ou une annonce |

Une erreur a toujours la forme `{"error": "code", "message": "texte à afficher"}`.

## Mettre en ligne sur Render

Le fichier `render.yaml`, à la racine du dépôt, crée le serveur et la base. Dans Render : **New > Blueprint**, choisir ce dépôt, puis valider. L'adresse obtenue se met dans `CustomFonts-Info.plist`, clé `PixolienAPIURL`.

## Avant d'ouvrir la bêta

- Héberger le serveur en https, avec des sauvegardes de la base.
- Être prévenu des inscriptions bêta : valider son adresse chez Brevo, puis remplir `BREVO_API_KEY` et
  `BETA_NOTIFY_EMAIL` dans Render. Sans `MAIL_FROM`, rien ne change pour les comptes de l'app.
- Activer les e-mails : créer une clé API Brevo, valider l'adresse d'expéditeur, puis remplir `BREVO_API_KEY`
  et `MAIL_FROM` dans Render. Dès qu'elles sont là, un compte doit confirmer son adresse avant d'utiliser l'app.
- Lire les signalements (table `report`) : aucune page admin pour l'instant.
- Limiter le nombre d'inscriptions par visiteur (proxy ou hébergeur).
