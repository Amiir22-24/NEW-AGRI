import 'user.dart';

class Meteo {
  final int id;
  final int userId;
  final String ville;
  final double temperature;
  final int humidite;
  final String description;
  final double ventVitesse;
  final DateTime dateObservation;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;

  Meteo({
    required this.id,
    required this.userId,
    required this.ville,
    required this.temperature,
    required this.humidite,
    required this.description,
    required this.ventVitesse,
    required this.dateObservation,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Meteo.fromJson(Map<String, dynamic> json) {
    return Meteo(
      id: json['id'],
      userId: json['user_id'],
      ville: json['ville'],
      temperature: json['temperature'].toDouble(),
      humidite: json['humidite'],
      description: json['description'],
      ventVitesse: json['vent_vitesse'].toDouble(),
      dateObservation: DateTime.parse(json['date_observation']),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'ville': ville,
      'temperature': temperature,
      'humidite': humidite,
      'description': description,
      'vent_vitesse': ventVitesse,
      'date_observation': dateObservation.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'user': user?.toJson(),
    };
  }

  Map<String, dynamic> toJsonForCreate() {
    return {
      'user_id': userId,
      'ville': ville,
      'temperature': temperature,
      'humidite': humidite,
      'description': description,
      'vent_vitesse': ventVitesse,
      'date_observation': dateObservation.toIso8601String(),
    };
  }

  Map<String, dynamic> toJsonForUpdate() {
    return {
      'ville': ville,
      'temperature': temperature,
      'humidite': humidite,
      'description': description,
      'vent_vitesse': ventVitesse,
      'date_observation': dateObservation.toIso8601String(),
    };
  }
}
