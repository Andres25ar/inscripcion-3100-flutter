class AlumnoModel {
  final int? id; // Puede ser null si el formulario es nuevo y no se guardó en BD
  final String nombre;
  final String apellido;
  final String dni;
  final String cuil;
  final int edad;
  final String telefono;
  final String correo;
  final String domicilio;
  final String establecimientoOrigen; // Escuela de la que viene
  final String salud;                  // Alergias, obras sociales, etc.
  final String inclusion;              // Si requiere proyecto de inclusión
  final bool judicializado;            // Situación legal especial

  AlumnoModel({
    this.id,
    required this.nombre,
    required this.apellido,
    required this.dni,
    required this.cuil,
    required this.edad,
    required this.telefono,
    required this.correo,
    required this.domicilio,
    required this.establecimientoOrigen,
    required this.salud,
    required this.inclusion,
    required this.judicializado,
  });

  factory AlumnoModel.fromJson(Map<String, dynamic> json) {
    return AlumnoModel(
      id: json['id'],
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'] ?? '',
      dni: json['dni'] ?? '',
      cuil: json['cuil'] ?? '',
      edad: json['edad'] ?? 0,
      telefono: json['telefono'] ?? '',
      correo: json['correo'] ?? '',
      domicilio: json['domicilio'] ?? '',
      establecimientoOrigen: json['establecimiento_origen'] ?? '',
      salud: json['salud'] ?? '',
      inclusion: json['inclusion'] ?? '',
      judicializado: json['judicializado'] == 1 || json['judicializado'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'dni': dni,
      'cuil': cuil,
      'edad': edad,
      'telefono': telefono,
      'correo': correo,
      'domicilio': domicilio,
      'establecimiento_origen': establecimientoOrigen,
      'salud': salud,
      'inclusion': inclusion,
      'judicializado': judicializado,
    };
  }
}