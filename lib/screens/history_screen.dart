import 'package:flutter/material.dart';
import '../models/health_data.dart';
import '../services/firebase_service.dart';
import '../widgets/health_chart_widget.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  int _selectedPeriod = 24; // période en heures par défaut

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        elevation: 0,
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sélecteur de période
              Text(
                'Période',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildPeriodButton('24h', 24),
                  const SizedBox(width: 8),
                  _buildPeriodButton('7j', 168),
                  const SizedBox(width: 8),
                  _buildPeriodButton('30j', 720),
                  const SizedBox(width: 8),
                  _buildPeriodButton('Tout', 10000),
                ],
              ),
              const SizedBox(height: 32),

              // Graphiques
              StreamBuilder<List<HealthData>>(
                stream: _firebaseService.getHistoryStream(hours: _selectedPeriod),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Card(
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Erreur: ${snapshot.error}',
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                      ),
                    );
                  }

                  final history = snapshot.data ?? [];

                  return Column(
                    children: [
                      HealthChartWidget(
                        historyData: history,
                        title: 'Rythme cardiaque',
                        dataType: 'heartRate',
                        lineColor: Colors.red,
                      ),
                      const SizedBox(height: 24),
                      HealthChartWidget(
                        historyData: history,
                        title: 'NO₂ dans l\'air',
                        dataType: 'no2',
                        lineColor: Colors.orange,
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

  Widget _buildPeriodButton(String label, int hours) {
    final isSelected = _selectedPeriod == hours;
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor:
              isSelected ? Colors.deepPurple : Colors.transparent,
        ),
        onPressed: () {
          setState(() {
            _selectedPeriod = hours;
          });
        },
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.deepPurple,
          ),
        ),
      ),
    );
  }
}
