# BusWatch Campus

**Application collaborative de suivi des bus universitaires — EST Nador**

Projet de module ILCS S3 « Développement Mobile », réalisé en Flutter/Dart.
L'application permet à l'étudiant de consulter une ligne en direct (arrêts ordonnés,
dernier signalement, ETA) et de publier un signalement rapide (ligne, arrêt, état,
affluence). Socle : SQLite local, recherche, anti-spam 2 minutes.

---

## 1. Problématique et objectifs

Les étudiants ne savent pas toujours quand passe le bus, dans quel état il se
trouve et s'il est plein. BusWatch Campus centralise et partage ces informations.

- Consulter les lignes et les arrêts dans leur ordre de passage.
- Voir les derniers signalements et l'heure estimée d'arrivée (ETA).
- Signaler le passage, un retard, une panne ou un bus complet.
- Indiquer l'affluence (1 à 3).
- Limiter les signalements répétitifs (2 minutes par ligne).

## 2. Fonctionnalités principales

| Écran | Contenu |
|---|---|
| Accueil | Bannière d'accueil, recherche, liste des lignes, signalements récents, FAB « Signaler un bus » |
| Lignes | Recherche dédiée (code, nom, arrêt) et liste complète |
| Détail d'une ligne | En-tête de trajet, carte « Prochain bus », dernier signalement, timeline avec ETA par arrêt et mentions « Passé » |
| Signalement | Choix de la ligne (ou ligne fixée depuis le détail), arrêt, état, affluence, compte à rebours anti-spam |

États d'erreur aimables avec bouton « Réessayer » sur l'accueil, le détail et le
formulaire. Les exceptions techniques ne sont envoyées que dans `debugPrint`.

## 3. Équipe et rôles

| Membre | Rôle |
|---|---|
| Sami SAHNOUNI | Application Flutter, SQLite, APK |
| Othmane BEN ATMANE | Recherche, analyse des besoins, spécifications |
| Taha LAYOUNI | Tests, interfaces, présentation |

Encadrant : M. Ouzayr RABHI. ILCS S3, EST Nador, 2026/2027. Module : Développement Mobile.

### Découpage du code (branches)

| Partie | Branche | Fichiers principaux |
|---|---|---|
| UI / Accueil | `feat/ui-home` | `main.dart`, `theme/`, `screens/home_screen.dart`, `screens/home_tab.dart`, `screens/lines_tab.dart`, `services/line_search.dart`, widgets d'accueil, `test/search_test.dart` |
| ETA / SQLite | `feat/eta-sqlite` | `models/`, `data/` (db_helper, demo_seeder, bus_repository), `services/eta_calculator.dart`, `screens/line_detail_screen.dart`, widgets de détail, tests associés |
| Formulaire / anti-spam | `feat/report-form` | `screens/add_report_screen.dart`, `widgets/status_badge.dart`, `widgets/crowd_chip.dart`, champs du formulaire, `test/anti_spam_test.dart` |

Chaque partie a été intégrée par Pull Request (#1 à #3), puis les corrections de
revue par la PR #4. Personne ne pousse directement sur `main` ; le propriétaire du
dépôt (`theOthmane`) fusionne les Pull Requests et prépare les livrables.

## 4. Technologies et packages

| Package | Rôle |
|---|---|
| Flutter / Dart | SDK et langage |
| `material_ui` | Interface Material 3 |
| `sqflite`, `path` | Base de données SQLite locale et chemins |
| `intl` | Formatage des heures `HH:mm` |
| `cupertino_icons` | Icônes iOS |
| `sqflite_common_ffi` (dev) | Tests SQLite sur ordinateur (`sqflite_common_ffi`) |
| `flutter_lints`, `flutter_test` | Lints et tests |

## 5. Architecture

```text
lib/
├── main.dart                  ouverture DB, seed, injection de BusRepository
├── theme/app_colors.dart
├── models/                    BusLine, BusStop, Report, ReportEntry
├── data/                      db_helper, demo_seeder, bus_repository
├── services/                  eta_calculator, line_search
├── screens/                   home_screen, home_tab, lines_tab,
│                              line_detail_screen, add_report_screen
└── widgets/                    cartes, chips, timeline, états d'erreur
```

Règle centrale : **UI → repository/service → SQLite**. Aucun écran n'importe
`DBHelper`. `main.dart` ouvre la base, amorce les données au premier lancement et
injecte `BusRepository` dans `HomeScreen`.

API du repository : `getLines`, `getStops`, `getStopsByLine`, `getLatestReport`,
`getRecentReports`, `addReport`, `close`.

## 6. Base de données

Schéma v3 (recréé lors d'une mise à jour — l'application n'est pas encore publiée) :

- `bus_lines` : `code`, `name`, `start_point`, `end_point`, `color_hex`.
- `bus_stops` : `line_id`, `name`, `stop_order`, `mins_from_prev`.
- `reports` : `line_id`, `stop_id`, `status` (PASSAGE/COMPLET/RETARD/PANNE),
  `crowd_level` (1–3), `created_at` (date du signalement, texte ISO-8601).

Données de démonstration : 5 lignes de 5 à 7 arrêts et 4 signalements récents.
La ligne L12 « Gare — Centre-Ville — EST Nador » sert d'exemple :

| Arrêt | Minutes depuis l'arrêt précédent |
|---|---|
| Gare Routière | 0 |
| Centre-Ville | 5 |
| Bibliothèque | 6 |
| Cité Universitaire | 8 |
| Faculté des Sciences | 4 |

Les signalements récents de l'accueil sont les derniers signalements toutes lignes
confondues (plus récent d'abord), sans limite d'âge. Pour l'ETA, la fenêtre « récente »
est la constante `reportMaxAge` (**30 minutes**) ; au-delà, le signalement est traité comme absent.

## 7. Règles ETA

`EtaCalculator.compute({report, stops, now})` renvoie une `List<StopEta>` avec une
heure `DateTime?` et un état `passed` / `current` / `upcoming`.

- Les arrêts déjà dépassés portent le libellé **Passé**.
- L'arrêt courant et les suivants affichent l'heure estimée `HH:mm`.
- Exemple vérifié par test : signalement à Centre-Ville à 08:10 →
  Bibliothèque 08:16, Cité Universitaire 08:24, Faculté des Sciences 08:28.
- Le signalement le plus récent de la ligne fait foi ; l'état et l'affluence n'influent pas sur l'ETA.
- Un signalement plus vieux que 30 minutes ne produit aucune ETA : l'écran
  affiche « Aucun signalement récent ».

## 8. Règles anti-spam

`EtaCalculator.canReport({lastReportTime, now})` renvoie la durée restante,
arrondie à la seconde supérieure. `Duration.zero` signifie que le signalement est
autorisé. Le délai est de **2 minutes par ligne** ; le formulaire affiche le
compte à rebours et un message aimable, avec réessai.

Les données sont stockées localement et ne sont pas partagées entre appareils.

## 9. Installation et exécution

Prérequis : Flutter SDK (Dart 3.14+), Android Studio ou VS Code, JDK/SDK Android
pour l'APK.

```bash
git clone https://github.com/theOthmane/buswatch-campus.git
cd buswatch-campus
flutter pub get
```

```bash
flutter run                            # émulateur / appareil Android
flutter test                           # 38 tests
flutter analyze                        # No issues found!
```

### APK de release

APK prêt à installer : [Releases → v1.0.0 → `app-release.apk`](https://github.com/theOthmane/buswatch-campus/releases/latest).

Pour le reconstruire :

```bash
flutter build apk --release
```

Sortie : `build/app/outputs/flutter-apk/app-release.apk`

### Captures d'écran

| Accueil | Détail de ligne (ETA) | Lignes |
|---|---|---|
| ![Accueil](demo/screenshots/01-home.png) | ![Détail](demo/screenshots/02-line-detail.png) | ![Lignes](demo/screenshots/03-lines-tab.png) |

| Formulaire de signalement | Blocage anti-spam |
|---|---|
| ![Formulaire](demo/screenshots/04-report-form.png) | ![Anti-spam](demo/screenshots/05-anti-spam.png) |

## 10. Workflow Git

- Personne ne pousse sur `main`.
- Chaque membre pousse sur sa propre branche (`feat/...`) puis ouvre une Pull
  Request vers `main`.
- Ordre de fusion : `feat/eta-sqlite` → `feat/ui-home` → `feat/report-form`.
- Après chaque fusion : `git pull`, `flutter pub get`, `flutter test`.

## 11. Limites et perspectives

- Données locales uniquement : pas de synchronisation entre appareils.
- ETA théorique, calculée à partir des durées entre arrêts (pas de GPS temps réel).
- Les signalements de démonstration vieillissent : après ~30 minutes, relancer
  l'application avec les données effacées ou publier un signalement frais avant
  la démo.
- Pour reproduire l'exemple L12 : effacer les données de l'application, régler
  l'horloge de l'appareil ou de l'émulateur sur 08:10 avant le premier lancement,
  puis ouvrir L12. La timeline affiche Passé / 08:10 / 08:16 / 08:24 / 08:28.
  `test/eta_calculator_test.dart` vérifie les mêmes valeurs.
- Perspectives : Firebase (Firestore + Auth), votes +1/−1 avec masquage à −3,
  statistiques `fl_chart`, comptes utilisateurs, localisation GPS.

---

**BusWatch Campus — projet académique EST Nador**
