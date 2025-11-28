import 'user.dart';

class Notification {
  final int id;
  final int userId;
  final String titre;
  final String message;
  final String type;
  final bool lu;
  final DateTime dateEnvoi;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;

  Notification({
    required this.id,
    required this.userId,
    required this.titre,
    required this.message,
    required this.type,
    required this.lu,
    required this.dateEnvoi,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'],
      userId: json['user_id'],
      titre: json['titre'],
      message: json['message'],
      type: json['type'],
      lu: json['lu'] == 1 || json['lu'] == true,
      dateEnvoi: DateTime.parse(json['date_envoi']),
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
      'titre': titre,
      'message': message,
      'type': type,
      'lu': lu,
      'date_envoi': dateEnvoi.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'user': user?.toJson(),
    };
  }

  Map<String, dynamic> toJsonForCreate() {
    return {
      'user_id': userId,
      'titre': titre,
      'message': message,
      'type': type,
      'lu': lu,
      'date_envoi': dateEnvoi.toIso8601String(),
    };
  }

  Map<String, dynamic> toJsonForUpdate() {
    return {
      'titre': titre,
      'message': message,
      'type': type,
      'lu': lu,
      'date_envoi': dateEnvoi.toIso8601String(),
    };
  }
}
