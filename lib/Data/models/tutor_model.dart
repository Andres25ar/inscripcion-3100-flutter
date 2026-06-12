class TutorModel {
  final int id;
  final String nombre;
  final String dni;
  final String cuil;
  final String telefono;
  final String correo;
  final String ocupacion;
  final String estudiosTerminados;
  final bool esTutorLegal;

  TutorModel({
    required this.id,
    required this.nombre,
    required this.dni,
    required this.cuil,
    required this.telefono,
    required this.correo,
    required this.ocupacion,
    required this.estudiosTerminados,
    required this.esTutorLegal,
  });

  factory TutorModel.fromJson(Map<String, dynamic> json) {
    return TutorModel(
      id: json['id'] ?? 0,
      nombre: json['nombre'] ?? '',
      dni: json['dni'] ?? '',
      cuil: json['cuil'] ?? '',
      telefono: json['telefono'] ?? '',
      correo: json['correo'] ?? '',
      ocupacion: json['ocupacion'] ?? '',
      estudiosTerminados: json['estudios_terminados'] ?? '',
      esTutorLegal: json['es_tutor_legal'] == 1 || json['es_tutor_legal'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'dni': dni,
      'cuil': cuil,
      'telefono': telefono,
      'correo': correo,
      'ocupacion': ocupacion,
      'estudios_terminados': estudiosTerminados,
      'es_tutor_legal': esTutorLegal,
    };
  }
}