class Validators {

  static String? email(String? value) {

    if (value == null || value.trim().isEmpty) {
      return 'Ingrese el email';
    }

    final bool emailValid = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    ).hasMatch(value);

    if (!emailValid) {
      return 'Email inválido';
    }

    return null;
  }


  static String? password(String? value) {

    if (value == null || value.isEmpty) {
      return 'Ingrese la contraseña';
    }

    if (value.length < 6) {
      return 'Mínimo 6 caracteres';
    }

    return null;
  }

  static String? requiredField(
      String? value,
      String field,
      ) {

    if (value == null || value.trim().isEmpty) {
      return 'Ingrese $field';
    }

    return null;
  }


  static String? required(String? value) {

    if (value == null || value.trim().isEmpty) {
      return 'Campo obligatorio';
    }

    return null;
  }

  static String? dni(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ingrese el DNI';
    final regex = RegExp(r'^\d{7,8}$'); // 7-8 dígitos
    if (!regex.hasMatch(value)) return 'DNI inválido';
    return null;
  }

  static String? cuil(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ingrese el CUIL';
    final regex = RegExp(r'^\d{2}-\d{8}-\d{1}$'); // formato XX-XXXXXXXX-X
    if (!regex.hasMatch(value)) return 'CUIL inválido (ej: 20-12345678-9)';
    return null;
  }
  static String? telefono(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ingrese el teléfono';
    final regex = RegExp(r'^\d{7,15}$'); // 7-15 dígitos
    if (!regex.hasMatch(value)) return 'Teléfono inválido';
    return null;
  }



  static String? fecha(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ingrese su fecha de nacimiento';
    // Validación simple para asegurar formato YYYY-MM-DD
    final dateRegExp = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!dateRegExp.hasMatch(value)) {
      return 'El formato debe ser YYYY-MM-DD';
    }
    return null;
  }


}