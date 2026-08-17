# Bass Yam — Application mobile

Application Flutter de la plateforme Doni-Doni : marché, boutiques partenaires,
groupages, tontines, commandes et notifications.

## Prérequis

- Flutter (canal stable), SDK Dart ^3.10.4
- Le backend `dOnid0ni-back-end` accessible

## Configuration de l'API

L'URL de l'API est injectée au build, sans modification du code :

```bash
# Serveur de recette (valeur par défaut)
flutter run

# Backend local, depuis un émulateur Android
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8081/api

# Backend local, depuis un simulateur iOS ou le web
flutter run --dart-define=API_BASE_URL=http://localhost:8081/api
```

Par défaut : `http://206.189.4.226:8181/api` (voir `lib/core/config/api_config.dart`).

## Architecture réseau

```
lib/core/
├── config/api_config.dart          URL de l'API et délais
├── network/api_client.dart         client HTTP, jeton, enveloppe ApiResponse, PageResponse
├── network/api_exception.dart      erreurs serveur et réseau, message affichable
├── models/                         modèles alignés sur les DTO du backend
├── repositories/                   un dépôt par domaine métier
└── widgets/vue_async.dart          états chargement / erreur / vide, images distantes
```

`ApiClient` ajoute automatiquement l'en-tête `Authorization: Bearer <jeton>`
quand une session est ouverte, déballe l'enveloppe `{ success, data }` du
backend et convertit les erreurs en `ApiException` porteuse d'un message
directement affichable.

## Authentification

| Étape | Endpoint |
|---|---|
| Envoi du code SMS | `POST /auth/send-otp` |
| Vérification du code | `POST /auth/verify-otp` |
| Connexion Google | `POST /auth/google` |
| Complétion du profil | `PUT /profil` |

Le backend crée le compte Keycloak dès la première validation de code : l'écran
d'inscription complète le profil d'un compte qui existe déjà. Le mode invité
(`isGuest`) est déterminé par la présence d'un jeton ; il autorise la lecture du
catalogue mais demande la connexion pour toute action.

## Écrans raccordés au backend

| Écran | Ressources |
|---|---|
| Accueil | `/profil`, `/categories/type/PRODUIT`, `/articles`, `/groupages/statut/OUVERT` |
| Marché, recherche, fiche produit | `/categories`, `/articles`, `/articles/recherche`, `/articles/{id}/fiche`, `/commandes` |
| Boutiques partenaires | `/categories/type/BOUTIQUE`, `/boutiques` |
| Groupages et sondage | `/groupages`, `/groupages/{id}/participer`, `/sondages`, `/pays/actifs` |
| Tontines | `/tontines/statut/{statut}`, `/tontines/{id}/participer`, `/tontines/{id}/mes-cotisations` |
| Notifications | `/notifications/mes`, `/notifications/{id}/lue`, `/notifications/toutes-lues` |
| Profil | `/profil`, `/profil/tableau-de-bord` |

## Commandes utiles

```bash
flutter pub get
flutter analyze
flutter run
flutter build apk --release
```
