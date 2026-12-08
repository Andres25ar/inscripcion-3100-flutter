# MEMORY.md — Memoria Persistente (App Móvil EET N° 3100)

> Leer al iniciar cada sesión. **Máximo ~50 líneas**: resumir o limpiar lo obsoleto al cerrar cada tarea. Las reglas estáticas viven en `AGENTS.md` y `docs/constitution.md`.

## Estado Actual
- Proyecto *Brownfield* operativo con SDD recién configurado (`docs/constitution.md`, `AGENTS.md`, `MEMORY.md`).
- `specs/001-auth-laravel-connection/`: **implementada**. Circuito de autenticación migrado a Laravel (30 tareas completadas). `flutter analyze` 0 errores, `flutter test` en verde.

## Decisiones Arquitectónicas Vigentes
- **Backend**: `ApiConfig.host` ya apunta a Laravel `http://localhost:8000/api` (Fase 1). Resto de la migración en fases siguientes.
- **Sesión**: persistida cifrada (`SessionStorageService` + `flutter_secure_storage`); caché de registro 7 días (`RegistrationCacheService`); rol efectivo por prioridad (`resolveEffectiveRole`).
- **Deuda técnica conocida (no tocar salvo spec)**:
  - Año lectivo `2026` hardcodeado en inscripción y gestión de cursos.
  - Servicios de módulos fuera de alcance (alumnos, cursos, inscripciones, notificaciones, reportes) usan el contrato viejo de `ApiClient` (`response['success']`) y quedan desincronizados en runtime.
  - Módulo inscripciones: edición/observación/aprobación/rechazo y parte de `InscriptionResponseModel`/`CourseRequestModel` siguen con contrato viejo (deuda); "Mis inscripciones" y IDs de inscripción ahora toleran UUID/contrato Laravel nuevo.

## Índice Rápido de Archivos
- **API y Red**: `lib/core/api/api_config.dart` · `lib/core/api/api_client.dart`
- **Auth y Estado**: `lib/main.dart` · `lib/data/providers/auth_provider.dart`
- **UI y Tema**: `lib/config/theme/app_theme.dart` · `lib/config/routes/app_routes.dart` · `lib/presentation/pages/secretary/`
- **Dominio Crítico**: `lib/presentation/widget/dni_scanner_widget.dart` · `lib/core/validators/validator.dart`

## Registro de Sesiones (Más reciente arriba)
- **2026-12-07 (Permisos y logo)**: Habilitados `android.permission.INTERNET`, `android.permission.CAMERA` en Android y `NSCameraUsageDescription` en iOS para `DniScannerWidget`; agregado `assets/images/logo-escuela.png` por separado. `flutter test` 106 en verde; `flutter analyze` sin errores (20 avisos/infos, sin `error`); `flutter analyze --no-fatal-warnings --no-fatal-infos` en verde.
- **2026-12-03 (Ícono)**: Regenerados los íconos de lanzamiento Android (`mipmap-*/ic_launcher.png`) e iOS (`AppIcon.appiconset/*.png`) a partir de `assets/images/logo.png` sin agregar dependencias. `flutter analyze` 0 errores, `flutter test` 106 en verde.
- **2026-12-03**: Fix assertion de `DropdownButton` en `NewInscriptionPage`: parseo seguro de `id`/`studentId`/`student_id` e igualdad `operator ==`/`hashCode` en `StudentResponseModel`, deduplicación y validación de `selectedStudent`/`selectedCourse` en `AcademicSelectionSection`, y limpieza de selección tras envío exitoso en `NewInscriptionPage`. Tests nuevos en `test/academic_selection_section_test.dart` (106 tests en verde, `flutter analyze` 0 errores).
- **2026-12-02**: Inscripción a años futuros para tutores (`CourseProvider` con `loadedYear`, selector de ciclo lectivo `[año actual..+2]` en `AcademicSelectionSection`, `NewInscriptionPage` y `EditInscriptionPage`) y traducción centralizada de turnos al español (`CourseResponseModel.formatShift`/`formattedShift`: Mañana, Tarde, Vespertino) en todas las vistas. Tests nuevos en `test/course_response_model_test.dart` y `test/academic_selection_section_test.dart` (104 tests en verde, `flutter analyze` 0 errores nuevos).
- **2026-11-28**: Consulta de tecnologías y requisitos de despliegue; sin cambios de código. Verificación: `flutter test` 100 en verde; `flutter analyze` 0 errores, 22 avisos/infos preexistentes.
- **2026-11-28**: Pantalla de inicio (`TutorHomePage`, `SecretaryHomePage`) mejorada con saludo, nombre completo, email, listado de alumnos a cargo (`StudentProvider` para `TUTOR`) y aviso de funcionalidades limitadas/panel web para roles `ADMINISTRATIVO` y `ADMINISTRADOR`. Corregido enlace **Inicio** y overflow en `AppDrawer` (`Navigator.pushNamedAndRemoveUntil` según rol). 5 tests nuevos en `test/home_and_drawer_test.dart` (100 tests en verde, `flutter analyze` 0 errores nuevos).
- **2026-11-27 (Detalle)**: Vista de detalle de inscripciones (`InscriptionDetailPage`): soporte para los 5 estados (`PENDING` sin campos de resolución; `OBSERVED` con observaciones y enlace a `EditInscriptionPage`; `PROPOSED_REASSIGNMENT` con curso propuesto y motivo; `APPROVED` con legajo/libro/folio y botón "Descargar comprobante"; `REJECTED` con detalle de resolución). Conectado desde `MyInscriptionsPage` y `AppRoutes.inscriptionDetail`. 5 tests nuevos en `test/inscription_detail_page_test.dart` (95 tests en verde, `flutter analyze` 0 errores nuevos).
- **2026-11-27**: Vista de edición de inscripciones (`EditInscriptionPage`): modelo `UpdateInscriptionRequestModel`, soporte multipart `_method: "PUT"` en `ApiClient.multipartPut`, precarga de datos previos, selector de cursos 2026, ciclo de vida de certificados (subir/reemplazar/quitar o desvincular), banner de observaciones para estado `OBSERVED`, navegación desde 3 puntitos en `MyInscriptionsPage` y registro en `AppRoutes.editInscription`. 7 tests nuevos (90 tests en verde, `flutter analyze` 0 errores nuevos).
- **2026-11-24**: Flujo de respuesta a propuesta de reasignación: modelo `InscriptionDetailResponseModel`, integración de `GET /api/registrations/me/{id}` y `PUT /api/registrations/{id}/reply-reassignment` (payload `{"accepted": bool}`), pantalla `ReassignmentProposalPage` (datos de alumno, comparativa curso original vs propuesto, motivo y observaciones, botones de Aceptar/Rechazar con diálogo de confirmación y redirección a `MyInscriptionsPage`). 10 tests nuevos en `test/inscription_detail_model_test.dart`, `test/reassignment_proposal_page_test.dart` y `test/my_inscriptions_options_test.dart` (83 tests en verde, `flutter analyze` 0 errores nuevos).
- **2026-11-23**: Botón de 3 puntitos en vista previa de inscripciones (`MyInscriptionsPage`): `PopupMenuButton` condicional con opciones: 'Ver detalle' (siempre), 'Editar' (PENDING u OBSERVED), 'Aceptar reasignación' (REASSIGNED/propuesta). Deprecaciones atendidas (`withValues`). 4 tests widget nuevos en `test/my_inscriptions_options_test.dart` (73 tests en verde, `flutter analyze` 0 errores nuevos).
- **2026-11-19**: Fix "Mis inscripciones" (UUID Laravel): `InscriptionResponseModel.fromJson` parseo defensivo; `StudentResponseModel.fromJson` tolera payload reducido; IDs a `String` en admin/tutor (reply/reasignación/aprobar/rechazar). Tests student con DNI string.
- **2026-11-18**: Alineación Laravel: Inscripción tutor (`NewInscriptionPage` multipart/certificados, `RegistrationService`, `CourseResponseModel` UUID); Perfil (`ProfilePage`, `CompleteProfilePage`, `RequestRoleChangePage`); Notificaciones tutor (`NotificationsPage`, `AppDrawer` badge); `RegisterPage` (CUIL con guiones, fecha adulto); Alumnos (`StudentService`, `StudentResponseModel`, DNI scan).
- **2026-11-12/13**: `specs/001-auth-laravel-connection/`: implementada (Fases 1-6, 30 tareas). Auth con persistencia cifrada, recuperación de contraseña, verificación de email y redirección según rol.
- **2026-10-26**: Auditoría inicial del código (baseline warnings preexistentes, 0 errores).
