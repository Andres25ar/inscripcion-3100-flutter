/// Cuerpo de la petición `POST /role-request` para solicitar un cambio de rol.
class RoleRequestModel {
  final String requestedRole;
  final String reason;

  RoleRequestModel({
    required this.requestedRole,
    required this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      'requested_role': requestedRole,
      'reason': reason,
    };
  }
}
