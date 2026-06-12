import 'alumno_model.dart';

class InscripcionModel {
  final int? id;
  final int idTutor;
  final AlumnoModel alumno; // Composición 1:1 con el Alumno
  final String ciclo;       // Ejemplo: "2026"
  final String curso;       // Ejemplo: "1º"
  final String division;    // Ejemplo: "A"
  final String turno;       // Ejemplo: "Mañana"
  final String especialidad;// Ejemplo: "Técnico en Informática"
  final String documentacion; // Checklist de papeles entregados
  final String asignaturasAdeudadas;
  final String estado;      // "Pendiente", "Completa" o "Validada"

  InscripcionModel({
    this.id,
    required this.idTutor,
    required this.alumno,
    required this.ciclo,
    required this.curso,
    required this.division,
    required this.turno,
    required this.especialidad,
    required this.documentacion,
    required this.asignaturasAdeudadas,
    this.estado = 'Pendiente', // Por defecto arranca en Pendiente
  });

  factory InscripcionModel.fromJson(Map<String, dynamic> json) {
    return InscripcionModel(
      id: json['id'],
      idTutor: json['id_tutor'] ?? 0,
      // Mapea el sub-objeto del alumno de manera limpia
      alumno: AlumnoModel.fromJson(json['alumno'] ?? {}),
      ciclo: json['ciclo'] ?? '',
      curso: json['curso'] ?? '',
      division: json['division'] ?? '',
      turno: json['turno'] ?? '',
      especialidad: json['especialidad'] ?? '',
      documentacion: json['documentacion'] ?? '',
      asignaturasAdeudadas: json['asignaturas_adeudadas'] ?? '',
      estado: json['estado'] ?? 'Pendiente',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_tutor': idTutor,
      'alumno': alumno.toJson(), // Transforma al alumno a formato JSON automáticamente
      'ciclo': ciclo,
      'curso': curso,
      'division': division,
      'turno': turno,
      'especialidad': especialidad,
      'documentacion': documentacion,
      'asignaturas_adeudadas': asignaturasAdeudadas,
      'estado': estado,
    };
  }
}