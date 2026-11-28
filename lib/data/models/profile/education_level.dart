/// Opciones de nivel educativo aceptadas por `PUT /profile/tutor`.
class EducationLevel {
  EducationLevel._();

  static const List<String> options = [
    'PRIMARIO',
    'SECUNDARIO',
    'TERCIARIO',
    'UNIVERSITARIO',
    'POSGRADO',
  ];
}
