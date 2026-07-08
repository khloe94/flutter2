# pointage2

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.




# Pointage — Application Flutter

## Structure des fichiers à créer dans VSCode

```
pointage/
├── pubspec.yaml
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── theme.dart
│   │   └── router.dart
│   ├── providers/
│   │   └── auth_provider.dart
│   └── screens/
│       ├── onboarding/
│       │   └── onboarding_screen.dart
│       ├── auth/
│       │   └── login_screen.dart
│       ├── admin/
│       │   ├── admin_shell.dart
│       │   ├── home_tab.dart
│       │   ├── pointages_tab.dart
│       │   ├── employes_tab.dart
│       │   ├── rapports_tab.dart
│       │   └── reglages_tab.dart
│       └── employe/
│           ├── employe_shell.dart
│           ├── pointage_tab.dart
│           ├── historique_tab.dart
│           └── profil_tab.dart
```

## Étapes d'installation

### 1. Créer le projet Flutter
```bash
flutter create pointage
cd pointage
```

### 2. Remplacer pubspec.yaml
Copiez le contenu du fichier `pubspec.yaml` fourni.

### 3. Installer les dépendances
```bash
flutter pub get
```

### 4. Créer les dossiers et fichiers
Créez les dossiers `lib/core/`, `lib/providers/`, `lib/screens/onboarding/`,
`lib/screens/auth/`, `lib/screens/admin/`, `lib/screens/employe/`
puis copiez chaque fichier .dart dans son dossier.

### 5. Lancer sur Chrome (Flutter Web)
```bash
flutter run -d chrome
```

## Logique QR Code

- **QR affiché à l'entrée** : chaque site a un QR code unique (contient `site_id`)
- **Employé scanne** ce QR à son arrivée → l'app envoie `{ user_id, site_id, timestamp }`
- **Backend valide** la géolocalisation + l'horaire → enregistre le pointage

## Variables à remplacer pour la production

Dans `auth_provider.dart`, remplacez le bloc `// Simulation` par :
```dart
final response = await http.post(
  Uri.parse('https://votre-api.com/api/auth/login'),
  body: jsonEncode({'email': email, 'password': password, 'role': role.name}),
  headers: {'Content-Type': 'application/json'},
);
```

## Packages utilisés

| Package | Usage |
|---------|-------|
| `go_router` | Navigation entre écrans |
| `provider` | Gestion de l'état (auth) |
| `shared_preferences` | Stockage local (token, first launch) |
| `mobile_scanner` | Scan QR code |
| `qr_flutter` | Génération QR code |
| `geolocator` | Géolocalisation GPS |
| `fl_chart` | Courbes et graphiques |
| `pdf` + `printing` | Export rapports PDF |
| `http` | Appels API backend |
aaWiybrcNVfoH2A6 PASSWORD OF USER admin




# Pointage Backend — Node.js + Express + MongoDB

## Installation

```bash
cd pointage_backend
npm install
```

## Configuration

Copie `.env.example` en `.env` et remplis :

```env
PORT=3000
MONGODB_URI=mongodb://localhost:27017/pointage
JWT_SECRET=change_moi_en_production_123456
JWT_EXPIRES_IN=7d
```

## Démarrage

```bash
# Développement (avec rechargement automatique)
npm run dev

# Production
npm start
```

## Toutes les routes API

### Authentification
| Méthode | Route | Description |
|---------|-------|-------------|
| POST | /api/auth/creer-entreprise | Créer entreprise + admin (onboarding) |
| POST | /api/auth/login | Connexion |
| GET  | /api/auth/me | Profil connecté |
| POST | /api/auth/logout | Déconnexion |

### Utilisateurs (Employés)
| Méthode | Route | Description |
|---------|-------|-------------|
| GET    | /api/utilisateurs | Liste tous les employés |
| POST   | /api/utilisateurs | Créer un employé |
| GET    | /api/utilisateurs/:id | Détail employé |
| PUT    | /api/utilisateurs/:id | Modifier employé |
| DELETE | /api/utilisateurs/:id | Supprimer employé |
| PATCH  | /api/utilisateurs/:id/statut | Activer/désactiver |

### Pointages
| Méthode | Route | Description |
|---------|-------|-------------|
| POST | /api/pointages/pointer | Pointer (arrivée ou départ) |
| GET  | /api/pointages/aujourd-hui | Pointages du jour (admin) |
| GET  | /api/pointages/mon-historique | Historique employé |
| POST | /api/pointages/manuel | Saisie manuelle (admin) |
| GET  | /api/pointages | Liste avec filtres |

### Rapports
| Méthode | Route | Description |
|---------|-------|-------------|
| GET | /api/rapports/stats | Stats globales |
| GET | /api/rapports/top-departements | Top 5 depts |
| GET | /api/rapports/evolution | Courbe présences |
| GET | /api/rapports/alertes | Alertes absences/retards |

### Configurations
| Méthode | Route | Description |
|---------|-------|-------------|
| GET/POST/DELETE | /api/sites | Sites de travail |
| GET/POST/DELETE | /api/departements | Départements |
| GET/POST/DELETE | /api/postes | Postes |
| GET/POST/DELETE | /api/horaires | Horaires |
| GET/PUT | /api/entreprises/moi | Mon entreprise |

## Connexion Flutter → Backend

Dans ton app Flutter, remplace l'URL de base :

```dart
// lib/core/api.dart
const String baseUrl = 'http://localhost:3000/api'; // local
// ou
const String baseUrl = 'https://ton-api.render.com/api'; // production
```

## Exemple login depuis Flutter

```dart
final response = await http.post(
  Uri.parse('$baseUrl/auth/login'),
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode({
    'email': email,
    'motDePasse': password,
  }),
);
final data = jsonDecode(response.body);
final token = data['token'];
final role = data['utilisateur']['role'];
```