# 🚀 Guide Rapide - Firebase Integration

## Qu'est-ce qui a changé?

Ton app reçoit maintenant les données **en temps réel depuis Firebase** au lieu de l'ESP32 local!

### ✨ Nouvelles fonctionnalités:

1. **Affichage temps réel** - Les données s'actualisent automatiquement
2. **Historique avec courbes** - Nouvel onglet pour visualiser l'historique
3. **Support du NO₂ + Rythme cardiaque** - Deux métriques suivies

---

## 📋 Configuration rapide (5 minutes)

### Étape 1: Créer la structure Firebase

Va sur https://console.firebase.google.com/project/airsense-1fad5/database/data

Crée ces deux nœuds:
```
- current (données actuelles)
- history (historique)
```

### Étape 2: Ajouter tes credentials Firebase

1. Va dans **Paramètres du projet** → **Comptes de service**
2. Copie la configuration et remplis [lib/services/firebase_options.dart](lib/services/firebase_options.dart)

**Exemple**:
```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'TON_API_KEY',
  appId: 'TON_APP_ID',
  messagingSenderId: 'TON_MESSAGING_ID',
  projectId: 'airsense-1fad5',
  authDomain: 'airsense-1fad5.firebaseapp.com',
  databaseURL: 'https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app',
  storageBucket: 'airsense-1fad5.appspot.com',
);
```

### Étape 3: Tester l'app

```bash
flutter pub get
flutter run
```

---

## 📊 Comment ça marche?

### Format des données dans Firebase:

```json
{
  "current": {
    "heart_rate": 72.5,
    "no2": 45.3,
    "timestamp": 1705330800000
  },
  "history": {
    "1": {
      "heart_rate": 70.2,
      "no2": 42.1,
      "timestamp": 1705327200000
    },
    "2": {
      "heart_rate": 75.1,
      "no2": 48.5,
      "timestamp": 1705323600000
    }
  }
}
```

### Mettre à jour les données:

**Avec cURL**:
```bash
# Données actuelles
curl -X PUT https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app/current.json \
  -d '{"heart_rate": 72.5, "no2": 45.3, "timestamp": '$(date +%s)'000}'

# Ajouter à l'historique
curl -X POST https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app/history.json \
  -d '{"heart_rate": 72.5, "no2": 45.3, "timestamp": '$(date +%s)'000}'
```

**Avec Python**:
```python
import firebase_admin
from firebase_admin import db
import time

# Initialiser
firebase_admin.initialize_app()

# Données actuelles
db.reference('/current').set({
    'heart_rate': 72.5,
    'no2': 45.3,
    'timestamp': int(time.time() * 1000)
})

# Ajouter à l'historique
db.reference('/history').push({
    'heart_rate': 72.5,
    'no2': 45.3,
    'timestamp': int(time.time() * 1000)
})
```

---

## 🎨 Écrans de l'app

### 1️⃣ **Accueil** (données actuelles)
- Rythme cardiaque en bpm
- NO₂ en µg/m³
- Mise à jour automatique en temps réel
- Indicateur de connexion

### 2️⃣ **Historique** (graphiques)
- Deux courbes (rythme cardiaque + NO₂)
- Filtre par période (24h, 7j, 30j, tout)
- Statistiques (min, moy, max)
- Mis à jour en temps réel

### 3️⃣ **Profil**
- Inchangé (à personnaliser)

---

## ⚠️ Points importants

### Sécurité:
Les données sont **publiques en lecture** par défaut. Pour la **production**, configure les règles de sécurité:

```json
{
  "rules": {
    "current": {
      ".read": true,
      ".write": "auth != null"
    },
    "history": {
      ".read": true,
      ".write": "auth != null"
    }
  }
}
```

### Timestamps:
Utilise toujours **millisecondes** (pas secondes):
```
timestamp = Date.now() // JavaScript
timestamp = int(time.time() * 1000) // Python
timestamp = System.currentTimeMillis() // Java
```

---

## 🔧 Structure du projet

```
lib/
├── main.dart                    ← Initialisation Firebase
├── models/
│   └── health_data.dart        ← Modèle de données
├── screens/
│   ├── home_screen.dart        ← Données actuelles (temps réel)
│   ├── history_screen.dart     ← Historique (graphiques)
│   └── profile_screen.dart     ← Profil
├── services/
│   ├── firebase_service.dart   ← Logique Firebase
│   └── firebase_options.dart   ← Configuration (À REMPLIR!)
└── widgets/
    ├── health_data_card.dart   ← Widget données actuelles
    └── health_chart_widget.dart ← Widget graphique
```

---

## 📱 Dépendances nouvelles

```yaml
firebase_core: ^3.0.0      # Firebase core
firebase_database: ^11.0.0 # Realtime Database
fl_chart: ^0.68.0         # Graphiques
```

---

## 🆘 Troubleshooting

### "Erreur de connexion Firebase"
→ Vérifie que `firebase_options.dart` est correctement rempli

### "Pas de données affichées"
→ Crée d'abord les nœuds `/current` et `/history` dans Firebase

### "Les graphiques ne s'affichent pas"
→ Assure-toi d'avoir des données dans `/history`

### "Timestamp invalide"
→ Utilise millisecondes, pas secondes!

---

## 📚 Documentation complète

Voir les fichiers:
- **FIREBASE_SETUP.md** - Configuration détaillée
- **INTEGRATION_SUMMARY.md** - Résumé technique

---

**Besoin de plus d'aide?** Consulte la doc Firebase officielle:
https://firebase.flutter.dev/docs/database/start
