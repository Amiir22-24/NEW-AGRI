import 'user.dart';

class Stock {
  final int id;
  final int userId;
  final String produit;
  final double quantite;
  final String unite;
  final DateTime dateEntree;
  final DateTime? dateSortie;
  final String statut;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;

  Stock({
    required this.id,
    required this.userId,
    required this.produit,
    required this.quantite,
    required this.unite,
    required this.dateEntree,
    this.dateSortie,
    required this.statut,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      id: json['id'],
      userId: json['user_id'],
      produit: json['produit'],
      quantite: json['quantite'].toDouble(),
      unite: json['unite'],
      dateEntree: DateTime.parse(json['date_entree']),
      dateSortie: json['date_sortie'] != null
          ? DateTime.parse(json['date_sortie'])
          : null,
      statut: json['statut'],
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
      'produit': produit,
      'quantite': quantite,
      'unite': unite,
      'date_entree': dateEntree.toIso8601String(),
      'date_sortie': dateSortie?.toIso8601String(),
      'statut': statut,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'user': user?.toJson(),
    };
  }

  Map<String, dynamic> toJsonForCreate() {
    return {
      'user_id': userId,
      'produit': produit,
      'quantite': quantite,
      'unite': unite,
      'date_entree': dateEntree.toIso8601String(),
      'date_sortie': dateSortie?.toIso8601String(),
      'statut': statut,
    };
  }

  Map<String, dynamic> toJsonForUpdate() {
    return {
      'produit': produit,
      'quantite': quantite,
      'unite': unite,
      'date_entree': dateEntree.toIso8601String(),
      'date_sortie': dateSortie?.toIso8601String(),
      'statut': statut,
    };
  }
}
