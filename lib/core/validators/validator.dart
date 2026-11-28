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

    if (value.length < 8 || value.length > 16) {
      return 'La contraseña debe tener entre 8 y 16 caracteres';
    }

    if (RegExp(r'\s').hasMatch(value)) {
      return 'La contraseña no debe contener espacios';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Debe incluir al menos una mayúscula';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Debe incluir al menos una minúscula';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Debe incluir al menos un número';
    }

    if (!RegExp(r'[!@#$%^&*()?_,.\-ñ]').hasMatch(value)) {
      return 'Debe incluir al menos un carácter especial';
    }

    return null;
  }

  static String? confirmPassword(String? password, String? confirmation) {
    if (confirmation == null || confirmation.isEmpty) {
      return 'Confirme la contraseña';
    }

    if (password != confirmation) {
      return 'Las contraseñas no coinciden';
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
    // Teléfono opcional: vacío es válido.
    if (value == null || value.trim().isEmpty) return null;

    final regex = RegExp(r'^\d{1,11}$'); // solo números, máximo 11
    if (!regex.hasMatch(value.trim())) {
      return 'Teléfono inválido (solo números, máximo 11)';
    }
    return null;
  }

  static String? fecha(String? value, {DateTime? now}) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingrese su fecha de nacimiento';
    }

    final trimmed = value.trim();

    final dateRegExp = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!dateRegExp.hasMatch(trimmed)) {
      return 'El formato debe ser YYYY-MM-DD';
    }

    final parts = trimmed.split('-');
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);

    if (year == null || month == null || day == null) {
      return 'Fecha inválida';
    }

    final date = DateTime(year, month, day);
    // Detecta fechas inexistentes (ej. 2026-02-30 normaliza a marzo).
    if (date.year != year || date.month != month || date.day != day) {
      return 'Fecha inválida';
    }

    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    if (date.isAfter(today)) {
      return 'La fecha no puede ser futura';
    }

    return null;
  }

  /// Valida una fecha de nacimiento que además debe corresponder a una
  /// persona mayor de 18 años.
  static String? fechaAdulto(String? value, {DateTime? now}) {
    final baseError = fecha(value, now: now);
    if (baseError != null) return baseError;

    final current = now ?? DateTime.now();
    final date = DateTime.parse(value!.trim());
    if (!isAdult(date, current)) {
      return 'Debés ser mayor de 18 años para registrarte';
    }

    return null;
  }

  /// Indica si [birthDate] corresponde a una persona de 18 años o más.
  ///
  /// Regla para nacidos el 29 de febrero: en años no bisiestos cumplen años el
  /// 28 de febrero.
  static bool isAdult(DateTime birthDate, DateTime now) {
    final targetYear = birthDate.year + 18;
    var month = birthDate.month;
    var day = birthDate.day;

    if (month == 2 && day == 29 && !_isLeapYear(targetYear)) {
      day = 28;
    }

    final birthday18 = DateTime(targetYear, month, day);
    final today = DateTime(now.year, now.month, now.day);
    return !today.isBefore(birthday18);
  }

  static bool _isLeapYear(int year) =>
      (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

}
