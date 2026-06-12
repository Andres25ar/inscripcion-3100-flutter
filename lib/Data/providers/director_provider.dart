import 'package:flutter/material.dart';
import '../models/auth/user_model.dart'; // Tu modelo de usuario
import '../services/user_service.dart';

class DirectivoProvider extends ChangeNotifier {
  final UserService  _usuarioService = UserService();

  // Estado local que escucharán las pantallas del Director
  List<UserModel> _administrativos = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters públicos
  List<UserModel> get administrativos => _administrativos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // --- 1. LISTAR ADMINISTRATIVOS ---
  Future<void> cargarAdministrativos() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      // Le pedimos al servicio solo los usuarios con rol 'Administrador'
      _administrativos = await _usuarioService.getUsuariosPorRol('Administrador');
    } catch (e) {
      _errorMessage = "Error al cargar el personal administrativo: $e";
    } finally {
      _setLoading(false);
    }
  }

  // --- 2. CREAR ADMINISTRATIVO (Alta) ---
  Future<bool> crearAdministrativo(UserModel nuevoAdmin) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final exito = await _usuarioService.crearUsuarioAdministrativo(nuevoAdmin);
      if (exito) {
        await cargarAdministrativos(); // Refrescamos la lista automáticamente
        return true;
      }
      _errorMessage = "El correo o usuario ya está en uso.";
      return false;
    } catch (e) {
      _errorMessage = "Error de red al registrar el usuario.";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // --- 3. EDITAR / MODIFICAR PERMISOS (Supervisar qué puede hacer) ---
  // Siguiendo tu regla: "Supervisar qué puede y qué no puede hacer cada Administrador"
  Future<bool> actualizarPermisosAdministrativo(String idUsuario, Map<String, bool> nuevosPermisos) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      // El servicio impacta esto en la base de datos (ej: puedeImprimir: true, puedeEditar: false)
      final exito = await _usuarioService.modificarPermisos(idUsuario, nuevosPermisos);
      if (exito) {
        await cargarAdministrativos(); // Refrescamos para ver los cambios reflejados
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = "No se pudieron guardar los cambios de permisos.";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // --- 4. ELIMINAR ADMINISTRATIVO (Baja) ---
  Future<bool> eliminarAdministrativo(String idUsuario) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final exito = await _usuarioService.darDeBajaUsuario(idUsuario);
      if (exito) {
        // En vez de recargar de la API, podemos removerlo directamente de la lista local
        _administrativos.removeWhere((admin) => admin.id == idUsuario);
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = "Error al intentar eliminar el usuario.";
      return false;
    } finally {
      _setLoading(false); // notifyListeners() se ejecuta acá adentro
    }
  }

  // Función auxiliar para cambiar el estado de carga y redibujar la UI
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); // <--- ¡Esto hace la magia de actualizar las pantallas del Director!
  }
}