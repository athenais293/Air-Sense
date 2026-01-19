class HealthData {
  final double heartRate;
  final String no2Level; // État: "NORMAL" ou "DETECTE"
  final DateTime timestamp;

  HealthData({
    required this.heartRate,
    required this.no2Level,
    required this.timestamp,
  });

  // Convertir depuis JSON
  factory HealthData.fromJson(Map<dynamic, dynamic> json) {
    return HealthData(
      heartRate: (json['heart_rate'] as num?)?.toDouble() ?? 0.0,
      no2Level: (json['no2'] as String?) ?? 'NORMAL',
      timestamp: json['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'heart_rate': heartRate,
        'no2': no2Level,
        'timestamp': timestamp.millisecondsSinceEpoch,
      };

  HealthData copyWith({
    double? heartRate,
    String? no2Level,
    DateTime? timestamp,
  }) {
    return HealthData(
      heartRate: heartRate ?? this.heartRate,
      no2Level: no2Level ?? this.no2Level,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() =>
      'HealthData(heartRate: $heartRate, no2: $no2Level, timestamp: $timestamp)';
}
