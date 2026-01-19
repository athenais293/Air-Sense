import 'package:flutter/material.dart';
import '../models/health_data.dart';
import '../services/firebase_service.dart';
import '../widgets/health_data_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Air Health Monitor'),
        elevation: 0,
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      body: StreamBuilder<HealthData>(
        stream: _firebaseService.getCurrentDataStream(),
        builder: (context, snapshot) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Indicateur de connexion
                  _buildConnectionIndicator(snapshot),
                  const SizedBox(height: 24),

                  // Données en temps réel
                  Text(
                    'Données actuelles',
                    style:
                        Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                  ),
                  const SizedBox(height: 12),
                  HealthDataCard(
                    data: snapshot.data,
                    isLoading: snapshot.connectionState ==
                        ConnectionState.waiting,
                    errorMessage: snapshot.hasError
                        ? 'Erreur: ${snapshot.error}'
                        : null,
                  ),
                  const SizedBox(height: 24),

                  // Info supplémentaire
                  _buildInfoSection(context),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildConnectionIndicator(
      AsyncSnapshot<HealthData> snapshot) {
    bool isConnected = snapshot.connectionState == ConnectionState.active &&
        !snapshot.hasError;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isConnected ? Colors.green.shade50 : Colors.orange.shade50,
        border: Border.all(
          color: isConnected ? Colors.green : Colors.orange,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isConnected ? Icons.cloud_done : Icons.cloud_queue,
            color: isConnected ? Colors.green : Colors.orange,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isConnected
                  ? 'Connecté - Données en temps réel'
                  : 'Connexion en cours...',
              style: TextStyle(
                color: isConnected ? Colors.green.shade700 : Colors.orange.shade700,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.deepPurple.shade50,
            Colors.blue.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.deepPurple.shade200,
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade300.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.info_outline,
                  color: Colors.deepPurple.shade600,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'À propos de Air Health Monitor',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple.shade700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoItem(
            icon: Icons.favorite_border,
            title: 'Rythme cardiaque',
            description: 'Suivi continu de votre fréquence cardiaque en temps réel',
            color: Colors.red,
          ),
          const SizedBox(height: 12),
          _buildDivider(),
          const SizedBox(height: 12),
          _buildInfoItem(
            icon: Icons.air,
            title: 'Qualité de l\'air (NO₂)',
            description: 'État de la pollution à l\'azote: Normal ou Détecté',
            color: Colors.orange,
          ),
          const SizedBox(height: 12),
          _buildDivider(),
          const SizedBox(height: 12),
          _buildInfoItem(
            icon: Icons.history,
            title: 'Historique détaillé',
            description: 'Consultez vos données sur 24h, 7 jours ou 30 jours',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildDivider(),
          const SizedBox(height: 12),
          _buildInfoItem(
            icon: Icons.cloud_done_outlined,
            title: 'Données temps réel',
            description: 'Synchronisées automatiquement via Firebase',
            color: Colors.green,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.deepPurple.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '💡 Cliquez sur BPM ou NO₂ pour accéder à l\'historique détaillé avec graphiques',
              style: TextStyle(
                fontSize: 12,
                color: Colors.deepPurple.shade700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            Colors.grey.shade300,
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
