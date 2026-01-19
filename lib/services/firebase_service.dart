import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/health_data.dart';
import 'firebase_options.dart';

// Fonction helper pour extraire les timestamps de manière sécurisée
DateTime _parseTimestamp(dynamic timestampData) {
  if (timestampData is int) {
    return DateTime.fromMillisecondsSinceEpoch(timestampData);
  }
  if (timestampData is num) {
    return DateTime.fromMillisecondsSinceEpoch(timestampData.toInt());
  }
  // Fallback: retourner maintenant
  return DateTime.now();
}

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();

  factory FirebaseService() {
    return _instance;
  }

  FirebaseService._internal();

  late FirebaseDatabase _database;
  bool _initialized = false;

  // Initialiser Firebase
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      _database = FirebaseDatabase.instance;
      _database.databaseURL =
          'https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app';

      _initialized = true;
    } catch (e) {
      print('Erreur d\'initialisation Firebase: $e');
      rethrow;
    }
  }

  // Récupérer les données actuelles en temps réel (HR et NO2)
  Stream<HealthData> getCurrentDataStream() {
    return _database
        .ref('capteurs')
        .onValue
        .asyncMap((event) async {
          if (event.snapshot.value == null) {
            return HealthData(
              heartRate: 0,
              no2Level: 'NORMAL',
              timestamp: DateTime.now(),
            );
          }

          final capteurs = event.snapshot.value as Map<dynamic, dynamic>;
          
          double heartRate = 0;
          String no2Level = 'NORMAL';
          DateTime timestamp = DateTime.now();

          // Récupérer HR latest
          if (capteurs['hr'] != null) {
            final hrData = capteurs['hr'] as Map<dynamic, dynamic>;
            if (hrData['latest'] != null) {
              final latest = hrData['latest'] as Map<dynamic, dynamic>;
              // La clé pour HR est 'bpm'
              heartRate = (latest['bpm'] as num?)?.toDouble() ?? 0;
              if (latest['timestamp_ms'] != null) {
                timestamp = _parseTimestamp(latest['timestamp_ms']);
              }
            }
          }

          // Récupérer NO2 latest
          if (capteurs['no2'] != null) {
            final no2Data = capteurs['no2'] as Map<dynamic, dynamic>;
            if (no2Data['latest'] != null) {
              final latest = no2Data['latest'] as Map<dynamic, dynamic>;
              // La clé pour NO2 est 'etat'
              no2Level = (latest['etat'] as String?) ?? 'NORMAL';
            }
          }

          return HealthData(
            heartRate: heartRate,
            no2Level: no2Level,
            timestamp: timestamp,
          );
        })
        .handleError((error) {
          print('Erreur stream actuel: $error');
        });
  }

  // Récupérer l'historique combiné (HR et NO2)
  Future<List<HealthData>> getHistory({int? limit}) async {
    try {
      final snapshot = await _database.ref('capteurs').get();

      if (!snapshot.exists) {
        return [];
      }

      final capteurs = snapshot.value as Map<dynamic, dynamic>;
      final combinedHistory = <DateTime, HealthData>{};

      // Récupérer historique HR
      if (capteurs['hr'] != null) {
        final hrData = capteurs['hr'] as Map<dynamic, dynamic>;
        if (hrData['history'] != null) {
          final history = hrData['history'] as Map<dynamic, dynamic>;
          for (var entry in history.entries) {
            final data = entry.value as Map<dynamic, dynamic>;
            final timestamp = _parseTimestamp(data['timestamp_ms']);
            
            if (combinedHistory.containsKey(timestamp)) {
              // La clé pour HR est 'bpm'
              combinedHistory[timestamp] = combinedHistory[timestamp]!
                  .copyWith(heartRate: (data['bpm'] as num?)?.toDouble() ?? 0);
            } else {
              combinedHistory[timestamp] = HealthData(
                heartRate: (data['bpm'] as num?)?.toDouble() ?? 0,
                no2Level: 'NORMAL',
                timestamp: timestamp,
              );
            }
          }
        }
      }

      // Récupérer historique NO2
      if (capteurs['no2'] != null) {
        final no2Data = capteurs['no2'] as Map<dynamic, dynamic>;
        if (no2Data['history'] != null) {
          final history = no2Data['history'] as Map<dynamic, dynamic>;
          for (var entry in history.entries) {
            final data = entry.value as Map<dynamic, dynamic>;
            final timestamp = _parseTimestamp(data['timestamp_ms']);
            
            if (combinedHistory.containsKey(timestamp)) {
              // La clé pour NO2 est 'etat'
              combinedHistory[timestamp] = combinedHistory[timestamp]!
                  .copyWith(no2Level: (data['etat'] as String?) ?? 'NORMAL');
            } else {
              combinedHistory[timestamp] = HealthData(
                heartRate: 0,
                no2Level: (data['etat'] as String?) ?? 'NORMAL',
                timestamp: timestamp,
              );
            }
          }
        }
      }

      var list = combinedHistory.values.toList();
      // Trier par timestamp (décroissant)
      list.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      // Limiter si nécessaire
      if (limit != null && list.length > limit) {
        return list.sublist(0, limit);
      }

      return list;
    } catch (e) {
      print('Erreur récupération historique: $e');
      return [];
    }
  }

  // Récupérer l'historique en stream (temps réel)
  // Params: hours = nombre d'heures en arrière à inclure (0 = tout), limit = nombre maxi d'entrées (0 = aucun limit)
  Stream<List<HealthData>> getHistoryStream({int hours = 0, int limit = 0}) {
    return _database.ref('capteurs').onValue.map<List<HealthData>>((event) {
          if (event.snapshot.value == null) {
            return [];
          }

          final capteurs = event.snapshot.value as Map<dynamic, dynamic>;
          final combinedHistory = <DateTime, HealthData>{};

          // Récupérer historique HR
          if (capteurs['hr'] != null) {
            final hrData = capteurs['hr'] as Map<dynamic, dynamic>;
            if (hrData['history'] != null) {
              final history = hrData['history'] as Map<dynamic, dynamic>;
              for (var entry in history.entries) {
                final data = entry.value as Map<dynamic, dynamic>;
                final timestamp = _parseTimestamp(data['timestamp_ms']);
                
                if (combinedHistory.containsKey(timestamp)) {
                  combinedHistory[timestamp] = combinedHistory[timestamp]!
                      .copyWith(heartRate: (data['bpm'] as num?)?.toDouble() ?? 0);
                } else {
                  combinedHistory[timestamp] = HealthData(
                    heartRate: (data['bpm'] as num?)?.toDouble() ?? 0,
                    no2Level: 'NORMAL',
                    timestamp: timestamp,
                  );
                }
              }
            }
          }

          // Récupérer historique NO2
          if (capteurs['no2'] != null) {
            final no2Data = capteurs['no2'] as Map<dynamic, dynamic>;
            if (no2Data['history'] != null) {
              final history = no2Data['history'] as Map<dynamic, dynamic>;
              for (var entry in history.entries) {
                final data = entry.value as Map<dynamic, dynamic>;
                final timestamp = _parseTimestamp(data['timestamp_ms']);
                
                if (combinedHistory.containsKey(timestamp)) {
                  combinedHistory[timestamp] = combinedHistory[timestamp]!
                      .copyWith(no2Level: (data['etat'] as String?) ?? 'NORMAL');
                } else {
                  combinedHistory[timestamp] = HealthData(
                    heartRate: 0,
                    no2Level: (data['etat'] as String?) ?? 'NORMAL',
                    timestamp: timestamp,
                  );
                }
              }
            }
          }

          var list = combinedHistory.values.toList();
          // Trier par timestamp (croissant = du plus ancien au plus récent)
          list.sort((a, b) => a.timestamp.compareTo(b.timestamp));

          // Filtrer sur la période si demandé
          if (hours > 0) {
            final cutoff = DateTime.now().subtract(Duration(hours: hours));
            list = list.where((d) => d.timestamp.isAfter(cutoff)).toList();
          }

          // Appliquer un limit si demandé (garder les plus récentes)
          if (limit > 0 && list.length > limit) {
            list = list.sublist(list.length - limit);
          }

          return list;
        }).handleError((error) {
          print('Erreur stream historique: $error');
          return <HealthData>[];
        });
  }

  // Sauvegarder une mesure HR (optionnel, si tu veux écrire depuis l'app)
  Future<void> saveHeartRateData(double value) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      await _database.ref('capteurs/hr/latest').set({
        'value': value,
        'timestamp': timestamp,
      });
      // Ajouter aussi à l'historique
      await _database.ref('capteurs/hr/history').push().set({
        'value': value,
        'timestamp': timestamp,
      });
    } catch (e) {
      print('Erreur sauvegarde HR: $e');
      rethrow;
    }
  }

  // Sauvegarder une mesure NO2 (optionnel, si tu veux écrire depuis l'app)
  Future<void> saveNo2Data(double value) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      await _database.ref('capteurs/no2/latest').set({
        'value': value,
        'timestamp': timestamp,
      });
      // Ajouter aussi à l'historique
      await _database.ref('capteurs/no2/history').push().set({
        'value': value,
        'timestamp': timestamp,
      });
    } catch (e) {
      print('Erreur sauvegarde NO2: $e');
      rethrow;
    }
  }
}
