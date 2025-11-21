import 'package:flutter/material.dart';
import '../models/health_data.dart';
import '../services/bluetooth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BluetoothService _bluetoothService = BluetoothService();
  HealthData? _currentData;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _bluetoothService.addListener(_onHealthDataReceived);
  }

  @override
  void dispose() {
    _bluetoothService.removeListener(_onHealthDataReceived);
    super.dispose();
  }

  void _onHealthDataReceived(HealthData data) {
    setState(() {
      _currentData = data;
      _errorMessage = null;
    });
  }

  Future<void> _connectToBracelet() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final success = await _bluetoothService.connectToBracelet('Mon Bracelet');
      if (success) {
        setState(() {
          _errorMessage = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Bracelet connecté avec succès !'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        setState(() {
          _errorMessage = 'Impossible de connecter le bracelet';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Déconnecter du bracelet
  Future<void> _disconnectBracelet() async {
    await _bluetoothService.disconnectBracelet();
    setState(() {
      _currentData = null;
      _errorMessage = 'Bracelet déconnecté';
    });
  }

  /// Synchroniser les données manuellement
  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final data = await _bluetoothService.fetchLatestData();
      setState(() {
        _currentData = data;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur lors de la synchronisation: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = Colors.deepPurple;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Air Health Monitor'),
        elevation: 0,
        backgroundColor: accentColor,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Statut de connexion
                _buildConnectionStatus(),
                const SizedBox(height: 24),

                // Message d'erreur
                if (_errorMessage != null) _buildErrorMessage(),
                const SizedBox(height: 16),

                // Boutons d'action
                if (!_bluetoothService.isConnected)
                  _buildConnectButton()
                else
                  _buildDisconnectButton(),
                const SizedBox(height: 32),

                // Données si connecté
                if (_bluetoothService.isConnected)
                  _buildHealthDataCards()
                else
                  _buildPlaceholder(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Widget pour le statut de connexion
  Widget _buildConnectionStatus() {
    final isConnected = _bluetoothService.isConnected;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isConnected ? Colors.green[100] : Colors.red[100],
        border: Border.all(
          color: isConnected ? Colors.green : Colors.red,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isConnected ? Icons.check_circle : Icons.cancel,
            color: isConnected ? Colors.green : Colors.red,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isConnected ? 'Bracelet connecté' : 'Bracelet déconnecté',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isConnected ? Colors.green[900] : Colors.red[900],
                  ),
                ),
                if (isConnected && _currentData != null)
                  Text(
                    'Dernière mise à jour: ${_currentData!.timestamp.hour}:${_currentData!.timestamp.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isConnected ? Colors.green[700] : Colors.red[700],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Widget pour les erreurs
  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        border: Border.all(color: Colors.red, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _errorMessage!,
        style: TextStyle(color: Colors.red[900], fontSize: 14),
      ),
    );
  }

  /// Bouton de connexion
  Widget _buildConnectButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _connectToBracelet,
        icon: _isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.white.withOpacity(0.8),
                  ),
                ),
              )
            : const Icon(Icons.bluetooth_connected),
        label: Text(
          _isLoading ? 'Connexion en cours...' : 'Connecter le bracelet',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  /// Bouton de déconnexion
  Widget _buildDisconnectButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _disconnectBracelet,
        icon: const Icon(Icons.bluetooth_disabled),
        label: const Text(
          'Déconnecter',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  /// Cartes de données santé
  Widget _buildHealthDataCards() {
    if (_currentData == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildDataCard(
                icon: Icons.favorite,
                label: 'Fréquence cardiaque',
                value: '${_currentData!.heartRate}',
                unit: 'BPM',
                color: Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDataCard(
                icon: Icons.air,
                label: 'Oxygène sanguin',
                value: '${_currentData!.spo2}',
                unit: '%',
                color: Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildDataCard(
                icon: Icons.thermostat,
                label: 'Température ext.',
                value: '${_currentData!.externalTemperature.toStringAsFixed(1)}',
                unit: '°C',
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDataCard(
                icon: Icons.cloud,
                label: 'Qualité de l\'air',
                value: '${_currentData!.airQuality}',
                unit: 'µg/m³',
                color: Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Carte individuelle de données
  Widget _buildDataCard({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            unit,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  /// Placeholder quand pas de données
  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bluetooth_searching,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Connectez votre bracelet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'pour commencer à voir vos données',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
