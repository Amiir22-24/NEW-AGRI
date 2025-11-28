class Rapport {
  final int? id;
  final int userId;
  final String titre;
  final String contenu;
  final String type;
  final DateTime dateCreation;
  final DateTime? updatedAt;

  Rapport({
    this.id,
    required this.userId,
    required this.titre,
    required this.contenu,
    required this.type,
    required this.dateCreation,
    this.updatedAt,
  });

  factory Rapport.fromJson(Map<String, dynamic> json) {
    return Rapport(
      id: json['id'],
      userId: json['user_id'],
      titre: json['titre'],
      contenu: json['contenu'],
      type: json['type'],
      dateCreation: DateTime.parse(json['date_creation']),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'titre': titre,
      'contenu': contenu,
      'type': type,
      'date_creation': dateCreation.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toJsonForCreate() {
    return {
      'user_id': userId,
      'titre': titre,
      'contenu': contenu,
      'type': type,
    };
  }

  Map<String, dynamic> toJsonForUpdate() {
    return {
      'titre': titre,
      'contenu': contenu,
      'type': type,
    };
  }
}
