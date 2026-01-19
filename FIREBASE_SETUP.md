# Configuration Firebase pour Air Health App

## 📋 Prérequis

- Un compte Firebase (https://firebase.google.com/)
- Le projet "airsense-1fad5" déjà configuré

## 🔧 Étapes de configuration

### 1. Récupérer les credentials Firebase

1. Allez sur https://console.firebase.google.com/
2. Sélectionnez le projet "airsense-1fad5"
3. Allez dans **Paramètres du projet** → **Comptes de service**
4. Cliquez sur "Générer une nouvelle clé privée" pour obtenir le JSON

### 2. Configuration par plateforme

#### Pour Android:
1. Allez dans **Paramètres du projet** → **Général**
2. Descendez et trouvez votre app Android
3. Téléchargez le fichier `google-services.json`
4. Placez le fichier dans `android/app/`

Modifiez `android/build.gradle`:
```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.3.15'
}
```

Modifiez `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

#### Pour iOS:
1. Téléchargez `GoogleService-Info.plist`
2. Ouvrez `Runner.xcworkspace` dans Xcode
3. Drag & drop le fichier dans le projet

#### Pour Web:
Modifiez [lib/services/firebase_options.dart](lib/services/firebase_options.dart) avec vos credentials:
```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_API_KEY',
  appId: 'YOUR_APP_ID',
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
  projectId: 'airsense-1fad5',
  authDomain: 'airsense-1fad5.firebaseapp.com',
  databaseURL: 'https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app',
  storageBucket: 'airsense-1fad5.appspot.com',
);
```

### 3. Structure de base de données requise

La base de données Firebase doit avoir la structure suivante:

```
{
  "capteurs": {
    "hr": {
      "latest": {
        "value": 72.5,
        "timestamp": 1705330800000
      },
      "history": {
        "entry_id_1": {
          "value": 70.2,
          "timestamp": 1705327200000
        },
        "entry_id_2": {
          "value": 75.1,
          "timestamp": 1705323600000
        }
      }
    },
    "no2": {
      "latest": {
        "value": 45.3,
        "timestamp": 1705330800000
      },
      "history": {
        "entry_id_1": {
          "value": 42.1,
          "timestamp": 1705327200000
        },
        "entry_id_2": {
          "value": 48.5,
          "timestamp": 1705323600000
        }
      }
    }
  }
}
```

**Structure:**
- `/capteurs/hr/latest` - Dernière valeur du rythme cardiaque
- `/capteurs/hr/history` - Historique du rythme cardiaque
- `/capteurs/no2/latest` - Dernière valeur du NO₂
- `/capteurs/no2/history` - Historique du NO₂

### 4. Sauvegarder des données depuis votre ESP32 ou backend

Example avec cURL:
```bash
# Mettre à jour le rythme cardiaque (latest)
curl -X PUT https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app/capteurs/hr/latest.json \
  -d '{"value": 72.5, "timestamp": 1705330800000}'

# Ajouter une entrée à l'historique HR
curl -X POST https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app/capteurs/hr/history.json \
  -d '{"value": 72.5, "timestamp": 1705330800000}'

# Mettre à jour le NO₂ (latest)
curl -X PUT https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app/capteurs/no2/latest.json \
  -d '{"value": 45.3, "timestamp": 1705330800000}'

# Ajouter une entrée à l'historique NO₂
curl -X POST https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app/capteurs/no2/history.json \
  -d '{"value": 45.3, "timestamp": 1705330800000}'
```

### 5. Règles de sécurité Firebase (important!)

Allez dans **Realtime Database** → **Règles** et configurez:

```json
{
  "rules": {
    "capteurs": {
      "hr": {
        "latest": {
          ".read": true,
          ".write": "auth != null || root.child('capteurs/hr/latest').exists()"
        },
        "history": {
          ".read": true,
          ".write": "auth != null || true"
        }
      },
      "no2": {
        "latest": {
          ".read": true,
          ".write": "auth != null || root.child('capteurs/no2/latest').exists()"
        },
        "history": {
          ".read": true,
          ".write": "auth != null || true"
        }
      }
    }
  }
}
```

**⚠️ Pour la production, sécurisez cela avec une authentification appropriée!**

## 🧪 Test

1. Lancez l'app: `flutter run`
2. L'écran d'accueil affichera les données actuelles en temps réel
3. L'onglet "Historique" affichera les courbes

## 📊 Affichage des données

### Écran Accueil:
- Rythme cardiaque en temps réel (bpm)
- NO₂ dans l'air en temps réel (µg/m³)
- Indicateur de connexion Firebase

### Écran Historique:
- Graphique du rythme cardiaque avec statistiques
- Graphique du NO₂ avec statistiques
- Filtrage par période (24h, 7j, 30j, tout)

## 🔗 Ressources

- Documentation Firebase Flutter: https://firebase.flutter.dev/
- Realtime Database: https://firebase.google.com/docs/database
- fl_chart: https://pub.dev/packages/fl_chart

## ⚙️ Dépendances ajoutées

```yaml
firebase_core: ^3.0.0      # Firebase core
firebase_database: ^11.0.0 # Realtime Database
fl_chart: ^0.68.0         # Graphiques
```

## 💡 Prochaines étapes

1. **Authentification**: Ajouter Firebase Auth si nécessaire
2. **Alertes**: Configurer des notifications quand NO₂ ou rythme cardiaque dépasse un seuil
3. **Export**: Ajouter l'export des données en CSV/PDF
4. **Modes**: Ajouter des modes de visualisation (tableau, résumé, etc.)
