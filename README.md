# ShowFlix

Votre cinémathèque personnelle, utilisable hors ligne. Films et séries, à voir ou déjà vus,
notes, statistiques, profils multiples, amis et listes partagées — dans une interface
sombre ou claire aux couleurs violet `#8B5CF6` / rose `#EC4899`, avec les polices
**Anton** et **Oswald**.

> Projet réalisé pour le Sujet 25 — Programmation Mobile (Licence 3, IUA).

---

## Sommaire

1. [Fonctionnalités](#fonctionnalités)
2. [Architecture](#architecture)
3. [Prérequis](#prérequis)
4. [Installation et lancement](#installation-et-lancement)
5. [Clé TMDB](#clé-tmdb)
6. [Base de données](#base-de-données)
7. [Navigation](#navigation)
8. [Réinitialiser les données](#réinitialiser-les-données)
9. [Dépannage](#dépannage)

---

## Fonctionnalités

### Comptes multi-profils
- Inscription en ligne par **pseudonyme + mot de passe + confirmation** ; le
  pseudo est vérifié globalement dans Supabase et le profil est aussi mis en
  cache dans SQLite.
- Mot de passe stocké haché (SHA-256 + sel aléatoire), jamais en clair.
- Pseudonymes uniques (insensibles à la casse), aucun compte pré-créé.
- « **Se souvenir de moi** » : le profil est proposé au lancement et une
  sélection le connecte sans mot de passe ; sinon, le mot de passe reste requis.
  Le choix de l’avatar est proposé après l’inscription.
- Plusieurs profils sur le même appareil ; déconnexion et suppression de compte.
- L’inscription nécessite Internet ; les comptes déjà mis en cache et leurs
  données restent disponibles hors ligne.
- Recherche d’utilisateurs par pseudo et demandes d’amitié entre appareils.
- Aucune récupération de mot de passe sans adresse réelle associée.
- Connexion Supabase par pseudonyme disponible pour les comptes en ligne ; le
  fournisseur Email Supabase utilise un identifiant technique invisible, sans
  adresse réelle ni récupération de mot de passe.

### Liste des titres (accueil)
- Onglets **À voir** / **Déjà vus** avec compteurs dynamiques.
- **Recherche instantanée** insensible aux accents et à la casse.
- **Tri** alphabétique, par note ou par année (croissant/décroissant).
- **Filtre multi-genres** dans une feuille dédiée.
- Grille à **2 colonnes**, badge de note, affiche locale ou illustration de secours.
- État vide soigné + bouton **Ajouter un titre**, action de partage de liste.

### Détail d’un titre
- Grande affiche, badges type/statut, métadonnées, synopsis, réalisateur et casting.
- Saison / épisode pour les séries, date de visionnage pour les titres vus.
- **Notation 0–5** interactive (grande zone cliquable), marquage vu / à voir.
- Modifier, partager et supprimer (avec confirmation).

### Ajout / modification
- Affiche locale **optionnelle** (copiée dans le stockage de l’application).
- Tous les champs : nom, type, genres, année, durée, plateforme, réalisateur,
  acteurs, synopsis, saison/épisode (séries), statut, note et date de visionnage.
- **Recherche TMDB** pour pré-remplir la fiche et télécharger l’affiche.
- Validation des champs, barre d’enregistrement fixe, messages de succès/erreur.

### Tableau de bord (Stats)
- Nombre de titres vus, note moyenne, temps de visionnage et temps restant.
- **Donut des genres** (fl_chart) avec légende et pourcentages.
- Séries en cours et derniers titres regardés.

### Profil et social
- Photo/avatar, nom, bio, statistiques et genre préféré.
- **Amis** : demandes d’amitié à accepter, synchronisées entre appareils.
- **Notifications** : cloche avec pastille, centre de notifications, acceptation
  ou refus d’une demande directement depuis la notification. Les événements
  arrivent en temps réel (Supabase Realtime), avec un rafraîchissement
  périodique de secours.
- **Listes partagées** : plusieurs listes par profil, privées ou visibles par les
  amis, lecture seule pour les autres, import d’un titre ou de toute la liste,
  synchronisées entre appareils.

### Réglages
- Thèmes **sombre / clair**, autoplay des bandes-annonces, notifications.
- Collection visible ou non par les amis.
- Modification de l’avatar, statistiques du compte, clé API TMDB.
- Déconnexion et suppression définitive du compte.

---

## Architecture

```
Showflix/
├── android/                        # Projet Android (applicationId com.showflix.showflix)
├── ios/                            # Projet iOS
├── assets/
│   ├── avatars/                    # Avatars proposés (DiceBear + cat.png)
│   ├── brand/                      # Logo et icône de lancement
│   └── images/                     # Visuels d’authentification (Dune, Arcane)
├── lib/
│   ├── main.dart                   # Initialisation (SQLite, préférences, ProviderScope)
│   ├── app.dart                    # MaterialApp.router, thème, localisation fr
│   ├── core/
│   │   ├── api_config.dart         # Clé TMDB (dart-define + préférence)
│   │   ├── app_palette.dart        # Couleurs, rayons, espacements
│   │   ├── app_router.dart         # GoRouter, redirection auth, ShellRoute
│   │   ├── app_theme.dart          # Thèmes Material 3 sombre et clair
│   │   ├── formatters.dart         # Durées, dates, notes
│   │   ├── text_utils.dart         # Normalisation accents/casse
│   │   └── validators.dart         # Validation formulaire et auth
│   ├── data/
│   │   ├── database/app_database.dart      # SQLite showflix_v2.db, schéma, index
│   │   ├── models/                          # Titre, UserProfile, SharedList, AppSettings
│   │   └── repositories/                    # Auth, Titre, SharedList, Friend
│   ├── providers/
│   │   ├── app_providers.dart      # Base de données, repositories, services
│   │   ├── auth_provider.dart      # Session et opérations de compte
│   │   ├── titres_provider.dart    # Liste, recherche, tri, filtre, CRUD
│   │   ├── dashboard_provider.dart # Statistiques et répartition des genres
│   │   ├── settings_provider.dart  # Thème et préférences du profil
│   │   └── social_providers.dart   # Amis, listes partagées, profils amis
│   ├── services/
│   │   ├── image_storage_service.dart # Copie durable des affiches/avatars
│   │   └── tmdb_service.dart          # Recherche, détails, crédits, plateformes
│   ├── screens/
│   │   ├── auth/                   # Connexion, inscription, choix d’avatar
│   │   ├── shell/main_shell.dart   # Barre de navigation principale
│   │   ├── titles/                 # Liste, détail, formulaire + recherche TMDB
│   │   ├── dashboard/              # Statistiques et donut
│   │   ├── profile/                # Profil, édition, ami, stats du compte
│   │   ├── lists/                  # Listes partagées et détail/import
│   │   └── settings/               # Réglages
│   └── widgets/                    # Boutons, champs, cartes, dialogues, etc.
├── test/widget_test.dart           # Tests unitaires (formatage, recherche, tri)
├── pubspec.yaml
├── SOURCES.md                      # Export complet du code source
└── README.md
```

### Choix techniques

- **État** : `flutter_riverpod` 3 (`Notifier` / `AsyncNotifier`). Les écrans
  observent des providers ; aucun accès direct à SQLite.
- **Navigation** : `go_router` avec redirection automatique selon la session.
- **Persistance** : SQLite (`sqflite`, mobile ; `sqflite_common_ffi`,
  desktop/tests) comme cache hors ligne, synchronisé avec Supabase/PostgreSQL.
- **Polices** : `google_fonts` (Anton pour les titres, Oswald pour le texte).
  Le premier lancement nécessite un accès réseau pour les télécharger.
- **Images** : `image_picker` + copie dans le répertoire documents de l’app ;
  affiches distantes via `cached_network_image`.
- **Graphiques** : `fl_chart` (donut des genres).
- **Sécurité locale** : `crypto` (SHA-256 salé) ; SQLite permet de consulter et
  modifier les données locales hors connexion.

---

## Prérequis

- **Flutter 3.44+** — projet vérifié avec Flutter **3.50.1** / Dart **3.14.0**.
- Un appareil Android (ou émulateur), un simulateur iOS, ou le bureau Windows.

```bash
flutter --version
flutter doctor
```

---

## Installation et lancement

```bash
cd Showflix
flutter pub get
flutter analyze      # aucune erreur attendue
flutter test         # 4 tests
```

### Sur le téléphone Android branché

```bash
flutter devices
flutter run -d 162742564B005331
```

Remplacer l’identifiant par celui affiché par `flutter devices` si besoin.

### APK de test

```bash
flutter build apk --debug
# build/app/outputs/flutter-apk/app-debug.apk
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

### Autres plateformes

```bash
flutter run -d windows
flutter run -d chrome
```

> Le bureau Windows requiert Visual Studio 2022 avec la charge
> « Développement Desktop en C++ » et le mode développeur activé.

---

## Clé TMDB

La recherche TMDB est **facultative** : sans clé, l’application fonctionne
entièrement en saisie manuelle.

### Fichier local `keys.json` (recommandé)

Créer à la racine du projet un fichier `keys.json`, **ignoré par Git** :

```json
{
  "TMDB_API_KEY": "votre_cle"
}
```

Puis compiler en référençant ce fichier :

```bash
flutter run -d 162742564B005331 --dart-define-from-file=keys.json
```

Le fichier peut aussi contenir `TMDB_READ_TOKEN` (jeton Bearer, prioritaire
sur la clé v3) ainsi que `SUPABASE_URL` et `SUPABASE_PUBLISHABLE_KEY`.
Vérifier qu’il reste hors du dépôt avec `git check-ignore keys.json`.

### Autres possibilités

1. **En argument** (déconseillé : la clé apparaît dans l’historique du shell) :

   ```bash
   flutter run -d 162742564B005331 --dart-define=TMDB_API_KEY=votre_cle
   flutter run -d 162742564B005331 --dart-define=TMDB_READ_TOKEN=votre_jeton
   ```

2. **Dans l’application** : *Réglages → Clé API TMDB*, enregistrée dans
   `SharedPreferences`. Elle n’est utilisée que si aucune clé ni jeton n’a été
   fourni à la compilation : **la valeur du build est toujours prioritaire**
   et la clé locale est alors ignorée.

Les clés fournies au build ne doivent jamais être écrites dans un fichier
suivi par Git, un commentaire ou un log. `keys.json` est ignoré ; ne jamais le
forcer avec `git add -f`.

Créer une clé gratuitement sur <https://www.themoviedb.org/settings/api>.
Les affiches distantes sont chargées depuis `image.tmdb.org`.

---

## Supabase

Le client Supabase est initialisé au démarrage avec l’URL racine du projet
(sans `/rest/v1/`) et une clé **Publishable**. Les valeurs du projet ShowFlix
sont fournies par défaut dans `lib/core/supabase_config.dart` et peuvent être
remplacées au build :

```bash
flutter run --dart-define=SUPABASE_URL=https://votre-projet.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_votre_cle
```

Ces deux variables peuvent aussi être placées dans `keys.json` et fournies
avec `--dart-define-from-file=keys.json`.

La clé Publishable est une clé cliente ; la sécurité des données doit être
assurée par les politiques RLS PostgreSQL. Ne jamais utiliser une clé
`service_role` ou `sb_secret_` dans l’application.

SQLite reste la base locale : le lancement et les fonctionnalités locales ne
dépendent pas d’une connexion Internet. **La création d’un compte, la
recherche d’un pseudo pour ajouter un ami et le changement de pseudonyme
nécessitent Internet** : l’inscription crée d’abord le compte Supabase et
vérifie l’unicité globale du pseudo avant son enregistrement local. Une fois
connecté, l’application synchronise les titres, amis, listes, éléments de
listes et réglages de profil après modification, au retour dans l’application
et au rétablissement du réseau.

Les modifications locales restent enregistrées dans SQLite hors ligne et sont
envoyées à la reconnexion ; les conflits de titres/listes sont résolus par la
dernière modification horodatée. Les suppressions hors ligne sont conservées
jusqu’à leur envoi à Supabase. Les demandes d’amitié sont enregistrées dans le
compte en ligne et restent aussi en cache local. Le pseudo, qui sert
d’identifiant de connexion, ne peut être modifié qu’avec une session en ligne
correspondant au profil ; la bio, l’avatar et la visibilité sont appliqués
localement puis poussés à la reconnexion.

Avant la première connexion distante, exécuter les migrations SQL dans l’ordre
des noms de fichiers depuis **Supabase → SQL Editor**. Si le schéma initial a
déjà été installé, exécuter les migrations suivantes, dans l’ordre : visibilité
des demandes d’amitié, horodatages de synchronisation, horodatage des éléments
de listes, recherche de profils par pseudo, puis demande d’ami fiable et
notifications temps réel (`20261209201000_friend_requests_notifications.sql`).
Après une mise à jour de l’application, exécuter toute nouvelle migration
ajoutée au dossier.

---

## Base de données

- Fichier : **`showflix_v2.db`**, version de schéma **8**.
- Créé au premier lancement, clés étrangères activées (`ON DELETE CASCADE`).
- Aucune donnée de démonstration : une installation neuve est vide.

### Tables

```sql
profiles (
  id, pseudo UNIQUE COLLATE NOCASE, password_hash, password_salt,
  remember_me, avatar, bio, is_public, notifications_enabled,
  autoplay_trailers, dark_mode, settings_dirty, created_at
)

titres (
  id, user_id → profiles.id, nom, type, genres, annee, duree,
  plateforme, realisateur, acteurs, synopsis, saison, episode,
  vu, note, date_visionnage, image_path, tmdb_id, date_ajout,
  remote_id, modified_at
)

shared_lists (
  id, owner_id → profiles.id, nom, description, is_public, created_at,
  remote_id, share_token, modified_at
)

shared_list_items (
  id, list_id → shared_lists.id, data (JSON du titre), added_at,
  remote_id, modified_at
)

friendships (
  user_id → profiles.id, friend_id → profiles.id,
  status, remote_id, created_at, updated_at, requested_by_me,
  PRIMARY KEY (user_id, friend_id)
)

notifications (
  id, user_id → profiles.id, type, title, body, profile_id,
  friendship_remote_id, dedupe_key, is_read, created_at,
  UNIQUE (user_id, dedupe_key)
)
```

Les genres sont stockés sous forme de liste JSON dans `titres.genres`.
Les éléments de listes partagées conservent un instantané JSON du titre : une
liste reste lisible même si le titre d’origine est supprimé. Les suppressions
distantes en attente sont conservées dans `sync_tombstones`. Le drapeau
`profiles.settings_dirty` signale les réglages de profil (avatar, bio,
visibilité) modifiés hors ligne, à pousser à la reconnexion.

---

## Navigation

```
/login ──► /register ──► /avatar
   │
   └──(session)──► ShellRoute
                     ├── /accueil        Liste des titres
                     ├── /stats          Tableau de bord
                     ├── /reglages       Réglages
                     └── /profil         Profil
                            ├── /profil/modifier
                            ├── /profil/statistiques
                            ├── /ami/:id
                            └── /listes ─► /liste/:id

/accueil ─► /titre/ajouter
         └► /titre/:id ─► /titre/:id/modifier
```

Toute route protégée redirige vers `/login` si aucune session n’est active.

---

## Réinitialiser les données

Tout est local : effacer les données de l’application supprime profils, titres,
listes et amitiés.

```bash
# Android : désinstalle l’app et sa base
adb uninstall com.showflix.showflix
flutter run -d 162742564B005331
```

Ou sur le téléphone : **Paramètres → Applications → ShowFlix → Stockage →
Effacer les données**.

---

## Dépannage

### Les polices ne s’affichent pas au premier lancement
`google_fonts` télécharge Anton et Oswald depuis le réseau. Vérifier la connexion
Internet, puis relancer l’application.

### La recherche TMDB indique « clé manquante »
Renseigner la clé dans *Réglages → Clé API TMDB*, ou compiler avec
`--dart-define-from-file=keys.json`. Le formulaire reste utilisable sans TMDB.

### Erreur de build après une mise à jour de Flutter
```bash
flutter clean
flutter pub get
flutter analyze
```

### « Building with plugins requires symlink support » (Windows)
Activer le **mode développeur** :
```powershell
start ms-settings:developers
```

---

**ShowFlix** — Flutter · Riverpod · go_router · SQLite · TMDB · fl_chart ·
google_fonts · Material 3.
