import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/gas_sensor_data.dart';

class GasSensorApi {
  final String baseUrl;

  GasSensorApi(this.baseUrl);

  /// Récupère UNE mesure depuis l’ESP32
  Future<GasSensorData> fetchOnce() async {
    final uri = Uri.parse('$baseUrl/value');
    final response = await http.get(uri).timeout(const Duration(seconds: 5));

    if (response.statusCode != 200) {
      throw Exception('Erreur HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final int raw = data['value'] as int;

    // 🔧 Conversion simple (à affiner plus tard)
    final double ppm = raw / 10.0;

    // Qualité ramenée sur 0–250 en fonction de la valeur brute
    final int quality = ((raw / 4095.0) * 250)
        .clamp(0, 250)
        .round();

    return GasSensorData(
      gasLevel: raw,
      ppm: ppm,
      quality: quality,
      timestamp: DateTime.now(),
    );
  }
}
