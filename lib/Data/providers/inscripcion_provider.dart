import 'package:flutter/material.dart';
import '../models/inscripcion_model.dart';
import '../services/inscripcion_service.dart';

class InscripcionProvider extends ChangeNotifier {
  // Instanciamos el servicio (el que simula la base de datos por ahora)
  final InscripcionService _inscripcionService = InscripcionService();

  // --- ESTADOS QUE LAS PANTALLAS VAN A ESCUCHAR ---
  List<InscripcionModel> _inscripciones = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters públicos para que la UI pueda leer los datos sin modificarlos directamente
  List<InscripcionModel> get inscripciones => _inscripciones;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // --- OPERACIÓN 1: LISTAR (Para Administradores o Secretarios) ---
  Future<void> cargarTodasLasInscripciones() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _inscripciones = await _inscripcionService.getAllInscripciones();
    } catch (e) {
      _errorMessage = "Error al cargar el listado de inscripciones: $e";
    } finally {
      _setLoading(false);
    }
  }

  // --- OPERACIÓN 2: LISTAR POR TUTOR (Para el rol de Padre/Tutor) ---
  Future<void> cargarInscripcionesPorTutor(int idTutor) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _inscripciones = await _inscripcionService.getInscripcionesPorTutor(idTutor);
    } catch (e) {
      _errorMessage = "No se pudieron obtener tus formularios: $e";
    } finally {
      _setLoading(false);
    }
  }

  // --- OPERACIÓN 3: CREAR / ENVIAR (Para el Tutor) ---
  Future<bool> crearNuevaInscripcion(InscripcionModel nuevaInscripcion) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final exito = await _inscripcionService.enviarInscripcion(nuevaInscripcion);
      if (exito) {
        // Si se guardó en el servidor, refrescamos la lista local del tutor automáticamente
        await cargarInscripcionesPorTutor(nuevaInscripcion.idTutor);
        return true;
      } else {
        _errorMessage = "El servidor rechazó el formulario. Revisa los datos.";
        return false;
      }
    } catch (e) {
      _errorMessage = "Hubo un fallo de red al enviar la inscripción.";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // --- OPERACIÓN 4: VALIDAR / EDITAR ESTADO (Para el Administrador) ---
  Future<bool> cambiarEstadoInscripcion(int idInscripcion, String nuevoEstado) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final exito = await _inscripcionService.actualizarEstadoInscripcion(idInscripcion, nuevoEstado);
      if (exito) {
        // Buscamos la inscripción en nuestra lista local y le cambiamos el estado en la pantalla inmediatamente
        final index = _inscripciones.indexWhere((element) => element.id == idInscripcion);
        if (index != -1) {
          // Como los modelos son inmutables (final), creamos una copia o alteramos la lista
          // En este escenario de prueba, recreamos el objeto mapeado o recargamos:
          await cargarTodasLasInscripciones();
        }
        return true;
      } else {
        _errorMessage = "No se pudo actualizar el estado de la inscripción.";
        return false;
      }
    } catch (e) {
      _errorMessage = "Error de conexión al intentar validar: $e";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // --- FUNCION AUXILIAR PARA NOTIFICAR CAMBIOS A UX ---
  void _setLoading(bool value) {
    _isLoading = value;
    // Esta línea avisa mágicamente a los botones y pantallas que redibujen la interfaz
    notifyListeners();
  }
}