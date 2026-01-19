# ✅ Adaptation à ta structure Firebase

J'ai mis à jour le code pour s'adapter à **ta structure réelle** de Firebase!

## 📊 Ta structure

```
/capteurs
  /hr                    ← Rythme cardiaque
    /latest              ← Dernière valeur
      value: 72.5
      timestamp: 1705330800000
    /history             ← Historique
      entry_1:
        value: 70.2
        timestamp: 1705327200000
      entry_2: ...
  /no2                   ← Dioxyde d'azote
    /latest              ← Dernière valeur
      value: 45.3
      timestamp: 1705330800000
    /history             ← Historique
      entry_1:
        value: 42.1
        timestamp: 1705327200000
      entry_2: ...
```

---

## 🔧 Fichiers modifiés

### `lib/services/firebase_service.dart`
Mis à jour pour:
- ✅ Lire `/capteurs/hr/latest` et `/capteurs/no2/latest`
- ✅ Lire `/capteurs/hr/history` et `/capteurs/no2/history`
- ✅ Combiner les deux en un objet `HealthData`
- ✅ Fonctions pour sauvegarder les données

### `lib/models/health_data.dart`
Ajout de:
- ✅ Méthode `copyWith()` pour mettre à jour les données

---

## 📝 Format des données

**Latest (données actuelles):**
```json
{
  "value": 72.5,
  "timestamp": 1705330800000
}
```

**History (historique):**
```json
{
  "entry_id": {
    "value": 70.2,
    "timestamp": 1705327200000
  }
}
```

---

## 🧪 Scripts de test

J'ai créé de nouveaux scripts adaptés à ta structure:

**Windows:**
```powershell
.\test_firebase_data_new.ps1
```

**Linux/Mac:**
```bash
bash test_firebase_data_new.sh
```

Ces scripts remplissent automatiquement:
- `/capteurs/hr/latest` et `/capteurs/hr/history`
- `/capteurs/no2/latest` et `/capteurs/no2/history`

---

## 🚀 Comment envoyer les données

### Mettre à jour le rythme cardiaque (latest):
```bash
curl -X PUT https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app/capteurs/hr/latest.json \
  -d '{"value": 72.5, "timestamp": 1705330800000}'
```

### Ajouter à l'historique du rythme cardiaque:
```bash
curl -X POST https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app/capteurs/hr/history.json \
  -d '{"value": 72.5, "timestamp": 1705330800000}'
```

### Mettre à jour le NO₂ (latest):
```bash
curl -X PUT https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app/capteurs/no2/latest.json \
  -d '{"value": 45.3, "timestamp": 1705330800000}'
```

### Ajouter à l'historique du NO₂:
```bash
curl -X POST https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app/capteurs/no2/history.json \
  -d '{"value": 45.3, "timestamp": 1705330800000}'
```

---

## 🐍 Exemple Python

```python
import firebase_admin
from firebase_admin import db
import time

firebase_admin.initialize_app()

timestamp = int(time.time() * 1000)

# Mettre à jour les données actuelles (latest)
db.reference('/capteurs/hr/latest').set({
    'value': 72.5,
    'timestamp': timestamp
})

db.reference('/capteurs/no2/latest').set({
    'value': 45.3,
    'timestamp': timestamp
})

# Ajouter à l'historique
db.reference('/capteurs/hr/history').push({
    'value': 72.5,
    'timestamp': timestamp
})

db.reference('/capteurs/no2/history').push({
    'value': 45.3,
    'timestamp': timestamp
})
```

---

## 📱 Fonctionnement de l'app

1. **HomeScreen** lit `/capteurs/hr/latest` et `/capteurs/no2/latest`
2. Affiche les données en temps réel
3. **HistoryScreen** lit `/capteurs/hr/history` et `/capteurs/no2/history`
4. Combine les deux historiques et affiche les courbes

---

## ✅ Prêt à l'emploi!

Le code fonctionne maintenant avec ta structure Firebase réelle. Pas besoin de changer la structure - c'est le code qui s'est adapté! 🎉

Teste avec:
```powershell
.\test_firebase_data_new.ps1
flutter run
```

---

## 🔍 Vérifier la structure

Tu peux vérifier que les données sont bien dans Firebase:
https://console.firebase.google.com/project/airsense-1fad5/database/data

Tu devrais voir:
```
/capteurs
  /hr/latest → {value, timestamp}
  /hr/history → {entry_1, entry_2, ...}
  /no2/latest → {value, timestamp}
  /no2/history → {entry_1, entry_2, ...}
```

✨ C'est tout ce qu'il faut!
