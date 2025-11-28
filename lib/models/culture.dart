import 'user.dart';

class Culture {
  final int id;
  final int userId;
  final String nom;
  final String type;
  final double surface;
  final DateTime datePlantation;
  final String etat;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;

  Culture({
    required this.id,
    required this.userId,
    required this.nom,
    required this.type,
    required this.surface,
    required this.datePlantation,
    required this.etat,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Culture.fromJson(Map<String, dynamic> json) {
    return Culture(
      id: json['id'],
      userId: json['user_id'],
      nom: json['nom'],
      type: json['type'],
      surface: json['surface'].toDouble(),
      datePlantation: DateTime.parse(json['date_plantation']),
      etat: json['etat'],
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
      'nom': nom,
      'type': type,
      'surface': surface,
      'date_plantation': datePlantation.toIso8601String(),
      'etat': etat,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'user': user?.toJson(),
    };
  }

  Map<String, dynamic> toJsonForCreate() {
    return {
      'user_id': userId,
      'nom': nom,
      'type': type,
      'surface': surface,
      'date_plantation': datePlantation.toIso8601String(),
      'etat': etat,
    };
  }

  Map<String, dynamic> toJsonForUpdate() {
    return {
      'nom': nom,
      'type': type,
      'surface': surface,
      'date_plantation': datePlantation.toIso8601String(),
      'etat': etat,
    };
  }
}
