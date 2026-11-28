# AGENTS.md — EET 3100 "República de la India" (Flutter App)

App móvil (Android/iOS) de inscripción y gestión escolar para la EET N° 3100.

## Stack y Estructura
- **Flutter / Dart `^3.11.3`** | Paquete: `inscripcion_eet31k00` (`package:inscripcion_eet31k00/...`)
- **Estado**: `provider` (`ChangeNotifier` registrado en `MultiProvider` en `lib/main.dart`)
- **Modelos**: `fromJson`/`toJson` manuales en `lib/data/models/<dominio>/` (sin codegen)
- **Capas**: `core/` (api, validators) → `config/` (theme, routes) → `data/` (models, services, providers) → `presentation/` (pages, widget)

## Comandos
- `flutter pub get` — instalar dependencias
- `flutter analyze` — lint (baseline: ~33 warnings preexistentes, **0 errores nuevos**)
- `flutter test` — ejecutar pruebas unitarias/widget
- `flutter run` — ejecutar en emulador/dispositivo

## Reglas y Trampas Conocidas
- **SDD**: Lee `docs/constitution.md`, `MEMORY.md` y la spec activa (`specs/NNN-*/`) antes de tocar código.
- **Roles**: Backend devuelve `ROLE_*` (ej. `ROLE_ADMINISTRADOR`), pero algunas vistas validan sin prefijo; comprobar ambas formas.
- **API**: Pasar `token` explícito a cada service; en `ApiClient` unificar header `Bearer $token` y tolerar cuerpos vacíos (`204`).
- **DNI Scanner**: No alterar los índices del split `@` en `dni_scanner_widget.dart` (`lastName=1, firstName=2, dni=4, birthdate=6`).
- **UI**: Usar solo colores de `AppTheme.*`, `CustomAppBar` + `AppDrawer` en pantallas nuevas, y textos de UI/commits en español.

## Límites y Verificación
- **Siempre**: Actualizar `MEMORY.md` (máx. 50 líneas) al terminar cada tarea y ejecutar `flutter analyze` + `flutter test`.
- **Pregunta antes**: Agregar paquetes en `pubspec.yaml`, cambiar `ApiConfig.host` o modificar archivos fuera de la spec.
- **Nunca**: Imprimir tokens/datos personales en logs, introducir `build_runner` o dejar errores en `flutter analyze`.
