import 'dart:async';
import '../models/health_data.dart';

/// Service de gestion Bluetooth pour communiquer avec le bracelet
class BluetoothService {
  static final BluetoothService _instance = BluetoothService._internal();

  factory BluetoothService() {
    return _instance;
  }

  BluetoothService._internal();

  bool _isConnected = false;
  final List<Function(HealthData)> _listeners = [];

  bool get isConnected => _isConnected;

  /// S'abonner aux changements de données santé
  void addListener(Function(HealthData) listener) {
    _listeners.add(listener);
  }

  void removeListener(Function(HealthData) listener) {
    _listeners.remove(listener);
  }

  /// Notifier tous les listeners des nouvelles données
  void _notifyListeners(HealthData data) {
    for (var listener in _listeners) {
      listener(data);
    }
  }

  /// Connecter au bracelet (simule une connexion)
  Future<bool> connectToBracelet(String deviceName) async {
    try {
      // Simulation de connexion (remplacer par vrai code Bluetooth)
      await Future.delayed(const Duration(seconds: 2));
      _isConnected = true;

      // Simuler la réception de données
      _simulateHealthDataStream();
      return true;
    } catch (e) {
      print('Erreur connexion: $e');
      return false;
    }
  }

  /// Déconnecter du bracelet
  Future<void> disconnectBracelet() async {
    _isConnected = false;
    _listeners.clear();
  }

  /// Simuler un flux de données (à remplacer par du vrai Bluetooth)
  void _simulateHealthDataStream() {
    Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_isConnected) {
        timer.cancel();
        return;
      }

      final data = HealthData(
        heartRate: 60 + (DateTime.now().millisecond % 40),
        spo2: 95 + (DateTime.now().millisecond % 5),
        externalTemperature: 20.0 + (DateTime.now().millisecond % 10) / 2,
        airQuality: 30 + (DateTime.now().millisecond % 50),
        timestamp: DateTime.now(),
        isConnected: true,
      );

      _notifyListeners(data);
    });
  }

  /// Récupérer les données actuelles du bracelet
  Future<HealthData> fetchLatestData() async {
    if (!_isConnected) {
      throw Exception('Bracelet non connecté');
    }

    // Simulation - remplacer par requête BLE réelle
    await Future.delayed(const Duration(milliseconds: 500));

    return HealthData(
      heartRate: 72,
      spo2: 98,
      externalTemperature: 22.5,
      airQuality: 45,
      timestamp: DateTime.now(),
      isConnected: true,
    );
  }
}
