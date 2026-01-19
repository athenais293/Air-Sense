import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/health_data.dart';

/// Fonction standalone pour construire le LineChart
LineChart _createLineChart(
  List<FlSpot> spots,
  double minX,
  double maxX,
  double minY,
  double maxY,
  Color lineColor,
) {
  final rangeY = (maxY - minY).abs();
  // Afficher ~3-4 labels de temps max pour éviter le chevauchement
  final intervalX = (maxX - minX) / 3.5;

  return LineChart(
    LineChartData(
      gridData: FlGridData(
        show: true,
        horizontalInterval: rangeY == 0 ? 1 : rangeY / 4,
        drawVerticalLine: false, // Pas de lignes verticales pour réduire le bruit
      ),
      titlesData: FlTitlesData(
        // Bas: labels de temps
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: intervalX == 0 ? 1 : intervalX,
            getTitlesWidget: (value, meta) {
              try {
                final dt = DateTime.fromMillisecondsSinceEpoch(value.toInt());
                final label = '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                );
              } catch (_) {
                return const SizedBox.shrink();
              }
            },
          ),
        ),
        // Gauche: labels de valeurs Y
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: rangeY == 0 ? 1 : rangeY / 4,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toStringAsFixed(0),
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              );
            },
          ),
        ),
        // Haut et droite: cachés
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.shade200)),
      minY: minY - rangeY * 0.1,
      maxY: maxY + rangeY * 0.1,
      minX: minX,
      maxX: maxX,
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: lineColor,
          barWidth: 2.5,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: true, color: lineColor.withOpacity(0.15)),
        ),
      ],
    ),
  );
}

class HealthChartWidget extends StatelessWidget {
  final List<HealthData> historyData;
  final String title;
  final String dataType;
  final Color lineColor;

  const HealthChartWidget({
    super.key,
    required this.historyData,
    required this.title,
    required this.dataType,
    required this.lineColor,
  });

  @override
  Widget build(BuildContext context) {
    if (historyData.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(child: Text('Aucune donnée pour $title')),
        ),
      );
    }

    // Filtrer seulement les données avec une valeur heartRate valide
    final validData = historyData.where((d) => d.heartRate > 0).toList();
    
    if (validData.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(child: Text('Aucune donnée valide pour $title')),
        ),
      );
    }

    final spots = <FlSpot>[];
    final timestamps = <double>[];
    for (final data in validData) {
      final value = data.heartRate; // Seulement heartRate pour les graphiques
      final ts = data.timestamp.millisecondsSinceEpoch.toDouble();
      timestamps.add(ts);
      spots.add(FlSpot(ts, value));
    }

    final values = spots.map((e) => e.y).toList();
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final minX = timestamps.reduce((a, b) => a < b ? a : b);
    final maxX = timestamps.reduce((a, b) => a > b ? a : b);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 280,
              child: _buildChart(spots, minX, maxX, minValue, maxValue),
            ),
            const SizedBox(height: 20),
            _buildStats(historyData, dataType),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(List<FlSpot> spots, double minX, double maxX, double minY, double maxY) {
    return _createLineChart(spots, minX, maxX, minY, maxY, lineColor);
  }

  Widget _buildStats(List<HealthData> data, String type) {
    // Filtrer seulement les données avec heartRate valide
    final validData = data.where((d) => d.heartRate > 0).toList();
    final values = validData.map((d) => d.heartRate).toList();
    
    final avg = values.isEmpty
        ? 0.0
        : values.reduce((a, b) => a + b) / values.length;
    final min = values.isEmpty
        ? 0.0
        : values.reduce((a, b) => a < b ? a : b);
    final max = values.isEmpty
        ? 0.0
        : values.reduce((a, b) => a > b ? a : b);

    final unit = 'bpm';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem('Min', min.toStringAsFixed(1), unit),
          Container(width: 1, height: 40, color: Colors.grey.shade300),
          _buildStatItem('Moy', avg.toStringAsFixed(1), unit),
          Container(width: 1, height: 40, color: Colors.grey.shade300),
          _buildStatItem('Max', max.toStringAsFixed(1), unit),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, String unit) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              TextSpan(
                text: ' $unit',
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
