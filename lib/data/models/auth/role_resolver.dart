/// Roles válidos del backend Laravel.
const String roleAdministrador = 'ADMINISTRADOR';
const String roleAdministrativo = 'ADMINISTRATIVO';
const String roleTutor = 'TUTOR';

/// Determina el rol efectivo priorizando ADMINISTRADOR > ADMINISTRATIVO > TUTOR.
///
/// Normaliza cada rol recibido: quita el prefijo `ROLE_`, pasa a mayúsculas y
/// recorta espacios. Devuelve `null` si no hay roles o si ninguno es reconocido.
String? resolveEffectiveRole(List<String> roles) {
  final normalized = roles
      .map(_normalizeRole)
      .where((role) => role.isNotEmpty)
      .toSet();

  if (normalized.contains(roleAdministrador)) return roleAdministrador;
  if (normalized.contains(roleAdministrativo)) return roleAdministrativo;
  if (normalized.contains(roleTutor)) return roleTutor;

  return null;
}

String _normalizeRole(String role) {
  var normalized = role.trim().toUpperCase();
  if (normalized.startsWith('ROLE_')) {
    normalized = normalized.substring('ROLE_'.length);
  }
  return normalized;
}
