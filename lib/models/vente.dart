import 'user.dart';

class Vente {
  final int id;
  final int userId;
  final String produit;
  final double quantite;
  final String unite;
  final double prixUnitaire;
  final double prixTotal;
  final DateTime dateVente;
  final String client;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;

  Vente({
    required this.id,
    required this.userId,
    required this.produit,
    required this.quantite,
    required this.unite,
    required this.prixUnitaire,
    required this.prixTotal,
    required this.dateVente,
    required this.client,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Vente.fromJson(Map<String, dynamic> json) {
    return Vente(
      id: json['id'],
      userId: json['user_id'],
      produit: json['produit'],
      quantite: json['quantite'].toDouble(),
      unite: json['unite'],
      prixUnitaire: json['prix_unitaire'].toDouble(),
      prixTotal: json['prix_total'].toDouble(),
      dateVente: DateTime.parse(json['date_vente']),
      client: json['client'],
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
      'prix_unitaire': prixUnitaire,
      'prix_total': prixTotal,
      'date_vente': dateVente.toIso8601String(),
      'client': client,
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
      'prix_unitaire': prixUnitaire,
      'prix_total': prixTotal,
      'date_vente': dateVente.toIso8601String(),
      'client': client,
    };
  }

  Map<String, dynamic> toJsonForUpdate() {
    return {
      'produit': produit,
      'quantite': quantite,
      'unite': unite,
      'prix_unitaire': prixUnitaire,
      'prix_total': prixTotal,
      'date_vente': dateVente.toIso8601String(),
      'client': client,
    };
  }
}
