import 'role_resolver.dart';

class UserModel {
  final String id;
  final String name;
  final String lastname;
  final String email;
  final List<String> roles;
  final String? userPhone;
  final String? birthdate;

  UserModel({
    required this.id,
    required this.name,
    required this.lastname,
    required this.email,
    required this.roles,
    this.userPhone,
    this.birthdate,
  });

  /// Rol efectivo según la prioridad ADMINISTRADOR > ADMINISTRATIVO > TUTOR.
  String? get effectiveRole => resolveEffectiveRole(roles);

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      lastname: json['lastname']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      roles: _parseRoles(json['role'] ?? json['roles']),
      userPhone: json['user_phone']?.toString(),
      birthdate: json['birthdate']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lastname': lastname,
      'email': email,
      'roles': roles,
      if (userPhone != null) 'user_phone': userPhone,
      if (birthdate != null) 'birthdate': birthdate,
    };
  }

  /// Normaliza `role` (string) o `roles` (array) a una lista de roles.
  static List<String> _parseRoles(dynamic raw) {
    if (raw == null) return [];
    if (raw is List) {
      return raw.map((e) => e.toString()).toList();
    }
    return [raw.toString()];
  }
}
