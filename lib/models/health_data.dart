/// Modèle pour les données de santé envoyées par le bracelet
class HealthData {
  final int heartRate;
  final int spo2;
  final double externalTemperature;
  final int airQuality;
  final DateTime timestamp;
  final bool isConnected;

  HealthData({
    required this.heartRate,
    required this.spo2,
    required this.externalTemperature,
    required this.airQuality,
    required this.timestamp,
    this.isConnected = true,
  });

  /// Crée une copie avec des modifications
  HealthData copyWith({
    int? heartRate,
    int? spo2,
    double? externalTemperature,
    int? airQuality,
    DateTime? timestamp,
    bool? isConnected,
  }) {
    return HealthData(
      heartRate: heartRate ?? this.heartRate,
      spo2: spo2 ?? this.spo2,
      externalTemperature: externalTemperature ?? this.externalTemperature,
      airQuality: airQuality ?? this.airQuality,
      timestamp: timestamp ?? this.timestamp,
      isConnected: isConnected ?? this.isConnected,
    );
  }
}
