# Air Health App 🏥📱

Application Flutter pour surveiller les données de santé en temps réel depuis un bracelet connecté.

## 🎯 Fonctionnalités

- **Connexion Bluetooth** : Connectez votre bracelet de santé
- **Suivi en temps réel** :
  - ❤️ Fréquence cardiaque (BPM)
  - 👣 Compteur de pas
  - 🌡️ Température corporelle
  - 🔥 Calories brûlées
- **Interface moderne** avec cartes de données colorées
- **Synchronisation manuelle** (pull-to-refresh)
- **Gestion d'état** robuste avec affichage des erreurs

## 📁 Structure du projet

```
lib/
├── main.dart                 # Entrée de l'app + configuration MaterialApp
├── models/
│   └── health_data.dart      # Modèle de données de santé
├── services/
│   └── bluetooth_service.dart # Service de communication Bluetooth
└── screens/
    └── home_screen.dart      # Écran d'accueil (statut + données)
```

## 🚀 Démarrage rapide

### 1. Installation des dépendances
```powershell
flutter pub get
```

### 2. Lancer l'app sur un appareil/émulateur
```powershell
flutter run
```

### 3. Tester les fonctionnalités
- Cliquez sur **"Connecter le bracelet"** pour simuler une connexion
- Observez les données simulées s'afficher en temps réel
- Tirez vers le bas pour rafraîchir les données
- Cliquez sur **"Déconnecter"** pour terminer la connexion

## 🔧 Prochaines étapes

### 1. **Intégration Bluetooth réelle**
Remplacer la simulation dans `lib/services/bluetooth_service.dart` par du vrai code BLE :
- Ajouter le package `flutter_blue_plus` ou `flutter_bluetooth_serial` au `pubspec.yaml`
- Implémenter la découverte de périphériques
- Configurer les permissions (Android/iOS)

### 2. **Ajout de dépendances Bluetooth**
```powershell
flutter pub add flutter_blue_plus
```

### 3. **Configuration native**
- **Android** : Ajouter permissions dans `android/app/src/AndroidManifest.xml`
- **iOS** : Ajouter NSBluetoothPeripheralUsageDescription dans `ios/Runner/Info.plist`

### 4. **Améliorations UI**
- Ajouter des graphiques de données avec `fl_chart`
- Historique des données avec stockage local
- Paramètres utilisateur

### 5. **Persistance des données**
- Intégrer `hive` ou `sqflite` pour sauvegarder les données localement
- Ajouter une base de données cloud (Firebase, etc.)

## 📝 Notes importantes

- **Simulation active** : Le `BluetoothService` envoie actuellement des données fictives toutes les 3 secondes
- **Pas de dépendances Bluetooth externes** : Le projet compile sans `flutter_blue` pour l'instant
- **État local uniquement** : Les données ne sont pas sauvegardées persistantes

## 🎓 Comment modifier le code

### Ajouter une nouvelle métrique
1. Modifier `lib/models/health_data.dart` : ajouter un champ
2. Modifier `lib/services/bluetooth_service.dart` : mettre à jour le simulateur
3. Modifier `lib/screens/home_screen.dart` : ajouter une nouvelle carte

### Exemple : Ajouter l'oxygène dans le sang (SpO2)
```dart
// Dans health_data.dart
class HealthData {
  final double spo2;  // Ajout
  // ...
}
```

## 📞 Support

Pour des questions ou améliorations, consultez la [documentation Flutter](https://flutter.dev) et [Dart](https://dart.dev).

---

**Bonne chance avec ton projet ! 🎉**
