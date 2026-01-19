import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/health_data.dart';

class NO2HistoryScreen extends StatefulWidget {
  const NO2HistoryScreen({super.key});

  @override
  State<NO2HistoryScreen> createState() => _NO2HistoryScreenState();
}

class _NO2HistoryScreenState extends State<NO2HistoryScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  int _selectedPeriod = 24; // heures

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique NO₂'),
        elevation: 0,
        backgroundColor: Colors.orange.shade600,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sélection de période
              _buildPeriodSelector(context),
              const SizedBox(height: 24),

              // Historique NO2
              Text(
                'État du NO₂',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              StreamBuilder<List<HealthData>>(
                stream: _firebaseService.getHistoryStream(
                  hours: _selectedPeriod,
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                      height: 300,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (snapshot.hasError) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Text(
                        'Erreur: ${snapshot.error}',
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    );
                  }

                  final data = snapshot.data ?? [];
                  if (data.isEmpty) {
                    return Container(
                      height: 300,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text('Aucune donnée disponible'),
                      ),
                    );
                  }

                  // Compter normal et détecté
                  int normalCount = 0;
                  int detectedCount = 0;

                  for (final item in data) {
                    if (item.no2Level.toUpperCase() == 'NORMAL') {
                      normalCount++;
                    } else if (item.no2Level.toUpperCase() == 'DETECTE') {
                      detectedCount++;
                    }
                  }

                  final total = data.length;
                  final normalPercent = total > 0 ? (normalCount * 100 ~/ total) : 0;
                  final detectedPercent = total > 0 ? (detectedCount * 100 ~/ total) : 0;

                  return Column(
                    children: [
                      // Statistiques
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange.shade300),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatBox(
                              'NORMAL',
                              normalCount,
                              normalPercent,
                              Colors.green,
                            ),
                            Container(
                              width: 1,
                              height: 60,
                              color: Colors.orange.shade300,
                            ),
                            _buildStatBox(
                              'DÉTECTÉ',
                              detectedCount,
                              detectedPercent,
                              Colors.red,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Timeline
                      Text(
                        'Timeline',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: data.length,
                        itemBuilder: (context, index) {
                          final item = data[index];
                          final isNormal = item.no2Level.toUpperCase() == 'NORMAL';
                          final color = isNormal ? Colors.green : Colors.red;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: color.withOpacity(0.5)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.no2Level,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: color,
                                        ),
                                      ),
                                      Text(
                                        _formatTime(item.timestamp),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, int count, int percent, Color color) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$percent%',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodSelector(BuildContext context) {
    final periods = [
      ('24h', 24),
      ('7j', 7 * 24),
      ('30j', 30 * 24),
      ('Tout', 0),
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade300),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: periods.map((period) {
          bool isSelected = _selectedPeriod == period.$2;
          return FilterChip(
            label: Text(period.$1),
            selected: isSelected,
            backgroundColor: Colors.white,
            selectedColor: Colors.orange.shade300,
            onSelected: (selected) {
              setState(() {
                _selectedPeriod = period.$2;
              });
            },
          );
        }).toList(),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
