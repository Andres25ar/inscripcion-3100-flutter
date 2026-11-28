# Constitución — App Móvil EET N° 3100 "República de la India"

Principios innegociables. Toda spec, plan y tarea debe respetarlos sin excepción.

1. **Prioridad de la Especificación (SDD)**: Ninguna funcionalidad ni cambio se implementa sin una spec aprobada en `specs/`. Si falta una definición o hay ambigüedad, el agente debe detenerse y preguntar.
2. **Simplicidad del Stack (Sin Codegen)**: Dart/Flutter puro con `provider` (`ChangeNotifier`) y modelos `fromJson`/`toJson` escritos a mano en `lib/data/models/<dominio>/`. Prohibido introducir `build_runner`, `freezed`, `json_serializable` u otros gestores de estado.
3. **Separación Estricta de Capas**: La UI (`lib/presentation/`) nunca realiza llamadas HTTP ni parsea JSON directamente; todo flujo sigue el camino `Page/Widget → Provider → Service → ApiClient`.
4. **Contrato Uniforme con el Backend**: Toda comunicación pasa por `ApiClient` (`lib/core/api/api_client.dart`) enviando `Authorization: Bearer <token>`, tolerando respuestas vacías (204) y validando tanto `ROLE_*` como el nombre corto del rol.
5. **Protección de Datos y Privacidad**: Prohibido imprimir (`print`/`debugPrint`) tokens JWT, contraseñas, DNI o cuerpos de respuesta con datos personales en consola o logs.
6. **Integridad de Reglas Críticas del Dominio**: Prohibido alterar los índices de parseo del escáner de DNI (`dni_scanner_widget.dart`) o hardcodear nuevos años lectivos fijos sin autorización explícita en la spec.
7. **Consistencia Visual y Accesibilidad**: Todos los colores deben provenir de `AppTheme.*` (prohibidos literales `Color(0xFF...)` sueltos); los enlaces usan un color azul definido en `AppTheme.*` de forma consistente en toda la app. `CustomAppBar` y `AppDrawer` se usan solo en pantallas con sesión iniciada (las pantallas previas al login no los muestran). Áreas táctiles mínimas de 48×48 dp.
8. **Restricción de Dependencias Externas**: Prohibición absoluta de agregar paquetes nuevos en `pubspec.yaml` sin aprobación explícita y previa del usuario.
9. **Idioma y Convenciones de Código**: Clases, variables, métodos, rutas de archivos  y commits en inglés; textos de interfaz de usuario, mensajes de error al usuario y comentarios en español.
10. **Calidad y Verificación Obligatoria**: Ninguna tarea se da por terminada sin que `flutter analyze` reporte 0 errores nuevos, los tests unitarios de lógica/modelos pasen en verde y `MEMORY.md` quede actualizado.
