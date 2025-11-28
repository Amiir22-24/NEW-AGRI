import 'user.dart';

class Recolte {
  final int id;
  final int userId;
  final String nom;
  final double quantite;
  final String unite;
  final DateTime dateRecolte;
  final String qualite;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;

  Recolte({
    required this.id,
    required this.userId,
    required this.nom,
    required this.quantite,
    required this.unite,
    required this.dateRecolte,
    required this.qualite,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Recolte.fromJson(Map<String, dynamic> json) {
    return Recolte(
      id: json['id'],
      userId: json['user_id'],
      nom: json['nom'],
      quantite: json['quantite'].toDouble(),
      unite: json['unite'],
      dateRecolte: DateTime.parse(json['date_recolte']),
      qualite: json['qualite'],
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
      'quantite': quantite,
      'unite': unite,
      'date_recolte': dateRecolte.toIso8601String(),
      'qualite': qualite,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'user': user?.toJson(),
    };
  }

  Map<String, dynamic> toJsonForCreate() {
    return {
      'user_id': userId,
      'nom': nom,
      'quantite': quantite,
      'unite': unite,
      'date_recolte': dateRecolte.toIso8601String(),
      'qualite': qualite,
    };
  }

  Map<String, dynamic> toJsonForUpdate() {
    return {
      'nom': nom,
      'quantite': quantite,
      'unite': unite,
      'date_recolte': dateRecolte.toIso8601String(),
      'qualite': qualite,
    };
  }
}
