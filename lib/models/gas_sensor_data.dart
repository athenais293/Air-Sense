/// Modèle pour les données du capteur de gaz
class GasSensorData {
  final int gasLevel;
  final double ppm;
  final int quality;
  final DateTime timestamp;

  GasSensorData({
    required this.gasLevel,
    required this.ppm,
    required this.quality,
    required this.timestamp,
  });

  /// Classification de la qualité du gaz
  String get qualityLabel {
    if (quality < 50) return 'Excellent';
    if (quality < 100) return 'Bon';
    if (quality < 150) return 'Modéré';
    if (quality < 200) return 'Mauvais';
    return 'Très mauvais';
  }

  /// Couleur basée sur la qualité
  String get riskLevel {
    if (quality < 50) return 'Sûr';
    if (quality < 100) return 'Normal';
    if (quality < 150) return 'Attention';
    if (quality < 200) return 'Dangereux';
    return 'Critique';
  }

  GasSensorData copyWith({
    int? gasLevel,
    double? ppm,
    int? quality,
    DateTime? timestamp,
  }) {
    return GasSensorData(
      gasLevel: gasLevel ?? this.gasLevel,
      ppm: ppm ?? this.ppm,
      quality: quality ?? this.quality,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
