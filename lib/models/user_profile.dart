/// Modèle pour les données utilisateur
class UserProfile {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final int age;
  final double height;
  final double weight;
  final String gender;
  final String? profileImageUrl;
  final DateTime createdAt;
  final List<EmergencyContact> emergencyContacts;

  UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.age,
    required this.height,
    required this.weight,
    required this.gender,
    this.profileImageUrl,
    required this.createdAt,
    this.emergencyContacts = const [],
  });

  /// Calcule l'IMC (Indice de Masse Corporelle)
  double get bmi {
    return weight / (height * height);
  }

  /// Classification de l'IMC
  String get bmiCategory {
    if (bmi < 18.5) return 'Maigreur';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Surpoids';
    return 'Obésité';
  }

  /// Crée une copie avec modifications
  UserProfile copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    int? age,
    double? height,
    double? weight,
    String? gender,
    String? profileImageUrl,
    DateTime? createdAt,
    List<EmergencyContact>? emergencyContacts,
  }) {
    return UserProfile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      age: age ?? this.age,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      gender: gender ?? this.gender,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
    );
  }
}

/// Modèle pour les contacts d'urgence
class EmergencyContact {
  final String id;
  final String name;
  final String phone;
  final String relationship;
  final bool isPrimary;

  EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.relationship,
    this.isPrimary = false,
  });

  EmergencyContact copyWith({
    String? id,
    String? name,
    String? phone,
    String? relationship,
    bool? isPrimary,
  }) {
    return EmergencyContact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relationship: relationship ?? this.relationship,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}
