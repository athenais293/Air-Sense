import 'package:flutter/material.dart';
import '../models/health_data.dart';
import '../services/firebase_service.dart';
import '../widgets/health_chart_widget.dart';

class HeartRateHistoryScreen extends StatefulWidget {
  const HeartRateHistoryScreen({super.key});

  @override
  State<HeartRateHistoryScreen> createState() => _HeartRateHistoryScreenState();
}

class _HeartRateHistoryScreenState extends State<HeartRateHistoryScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  int _selectedPeriod = 24; // heures

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique Fréquence Cardiaque'),
        elevation: 0,
        backgroundColor: Colors.blue.shade600,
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

              // Graphique
              Text(
                'Historique BPM',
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

                  return HealthChartWidget(
                    title: 'Fréquence Cardiaque',
                    historyData: data,
                    dataType: 'heartRate',
                    lineColor: Colors.blue.shade600,
                  );
                },
              ),
            ],
          ),
        ),
      ),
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
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade300),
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
            selectedColor: Colors.blue.shade300,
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
}
