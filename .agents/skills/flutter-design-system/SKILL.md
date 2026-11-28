---
name: flutter-design-system
description: Manual de diseño, catálogo de widgets, tokens y convenciones de UI para lib/presentation/ en la app móvil EET N° 3100.
triggers: ["ui", "widget", "page", "diseño", "theme", "pantalla", "presentation"]
---

# Design System & UI Guide — EET N° 3100

Guía técnica innegociable para crear o modificar pantallas (`lib/presentation/pages/`) y componentes (`lib/presentation/widget/`).

## 1. Tokens de Color y Tema (`AppTheme`)
Definidos en `lib/config/theme/app_theme.dart`:
- `AppTheme.primaryColor`: `Color(0xFF041E88)` (Azul institucional base).
- `AppTheme.accentColor`: `Color(0xFFE67E22)` (Naranja acento tecnológico / advertencia).
- `AppTheme.backgroundColor`: `Color(0xFFF8F9FA)` (Gris claro de fondo de pantalla).
- `AppTheme.surfaceColor`: `Colors.white` (Fondo de tarjetas, modales y campos).
- `AppTheme.textMain`: `Color(0xFF2C3E50)` (Texto principal azul oscuro).
- **Semánticos y de Estado**: Secundario/aclaraciones `#7F8C8D`, Éxito/Aprobado `Colors.green` (verde institucional en logo `#2E7D32`), Error/Rechazado `Colors.red` / `Colors.redAccent`, Pendiente `Colors.orange`, Reasignado `AppTheme.accentColor`.
> ⚠️ **PROHIBICIÓN**: Nunca declares `Color(0xFF...)` literales ni uses `Colors.*` sueltos en `lib/presentation/`. Usa siempre `AppTheme.*` o `Theme.of(context)`.

## 2. Catálogo de Widgets Reutilizables (Anti-Duplicación)
Reutilizar obligatoriamente estos widgets antes de construir nuevos:

### Layout y Navegación
- `CustomAppBar({Key? key, required String title})`: AppBar institucional centrada con logo (`assets/images/logo2.png`) y flecha/iconos blancos.
- `AppDrawer()`: Menú lateral con avatar (inicial de nombre) y navegación contextual por rol vía `AuthProvider.currentUser`.

### Controles Base y Feedback
- `CustomButton({Key? key, required String text, required VoidCallback? onPressed, bool loading = false, bool enabled = true, Color activeColor = const Color(0xFF041E88), Color disabledColor = Colors.grey})`: Botón principal ancho completo (50dp alto, border radius 10px).
- `CustomTextField({Key? key, required TextEditingController controller, required String label, IconData? icon, bool obscureText = false, String? Function(String?)? validator, TextInputType keyboardType = TextInputType.text, bool enabled = true, Widget? suffixIcon})`: Input estilizado; conectar validadores con `Validators.*` (`lib/core/validators/validator.dart`).
- `ToastService`: Feedback flotante al usuario mediante `ToastService.success(msg)`, `ToastService.error(msg)` y `ToastService.info(msg)`.

### Tarjetas y Secciones de Negocio
- `DashboardCard({Key? key, required String title, IconData? icon, String? subtitle, String? imageUrl, VoidCallback? onTap})` (en `lib/presentation/widget/dashboar_card.dart`): Card institucional (radius 16px, elevation 3) para accesos rápidos.
- `AcademicSelectionSection({Key? key, required List<StudentResponseModel> students, required List<CourseResponseModel> courses, required StudentResponseModel? selectedStudent, required CourseResponseModel? selectedCourse, required ValueChanged<StudentResponseModel?> onStudentChanged, required ValueChanged<CourseResponseModel?> onCourseChanged})`: Card de selección de alumno y curso.
- `HealthDetailsSection({Key? key, required TextEditingController institutionController, required bool photoAuth, required ValueChanged<bool> onPhotoAuthChanged, required bool healthProblem, required ValueChanged<bool> onHealthChanged, required TextEditingController healthDetailsController, required bool inclusionStudent, required ValueChanged<bool> onInclusionChanged, required TextEditingController inclusionDetailsController, String? inclusionCertName, required VoidCallback onPickInclusionCert, required bool legalProceedings, required ValueChanged<bool> onLegalChanged, required TextEditingController legalDetailsController, String? legalCertName, required VoidCallback onPickLegalCert, required bool contactImpediment, required ValueChanged<bool> onContactChanged, required TextEditingController contactDetailsController})`: Formulario médico/legal.
- `DniScannerWidget()`: Escáner de código de barras PDF417 de DNI argentino vía `mobile_scanner`. Retorna por `Navigator.pop(context, Map<String, String>)` con claves: `lastName`, `firstName`, `dni`, `birthdate` (YYYY-MM-DD). No alterar los índices del split `@` (1, 2, 4, 6).
- `AcademicYearCard({Key? key, required int year, required bool isActive, required VoidCallback onManageCourses, required VoidCallback onCloneYear})`: Tarjeta de gestión de ciclo lectivo.
- `CourseCard({Key? key, required CourseResponseModel course, required VoidCallback onViewDetails, required VoidCallback onEdit})`: Tarjeta de curso con cupos y pendientes.
- `RegistrationCard({Key? key, required int registrationId, required String studentFullName, required String studentDni, required String institutionOfOrigin, required String status, required VoidCallback onApprove, required VoidCallback onReject, required VoidCallback onReassign})`: Tarjeta de solicitudes de inscripción con botones de acción.

## 3. Navegación y Pantallas
- **Rutas nombradas centralizadas** en `AppRoutes` (`lib/config/routes/app_routes.dart`):
  `/welcome`, `/login`, `/register`, `/tutor`, `/secretary`, `/students`, `/student/add`, `/inscription/new`, `/profile`, `/inscriptions`, `/notifications`, `/staff`.
- **Rutas con argumentos / detalle**: Usar `Navigator.push(context, MaterialPageRoute(builder: (_) => Vista(args)))` tipado (`EditStudentPage`, `CourseDetailsPage`, `PendingRegistrationsPage`, `ManageCoursesPage`).
- **Prohibido**: No usar `go_router` ni otros gestores de rutas externos.

## 4. Pureza de la Capa Presentation
- **Regla estricta**: Los archivos en `lib/presentation/` NUNCA importan `lib/data/services/` ni `lib/core/api/`.
- El acceso a datos y lógica es EXCLUSIVAMENTE a través de `Provider` con `context.watch<T>()`, `context.read<T>()` o `Consumer<T>`.
- **Providers registrados en `lib/main.dart`**:
  - *Generales / Tutor*: `AuthProvider`, `UserProvider`, `CourseProvider`, `StudentProvider`, `RegistrationProvider`.
  - *Secretaría / Admin*: `RegistrationAdminProvider`, `CourseAdminProvider`, `UserAdminProvider`, `NotificationProvider`.

## 5. Tipografía, Radios y Accesibilidad
- **Escala tipográfica**: `headlineMedium` (24px bold, `textMain`), `bodyLarge` (16px regular, `textMain`), `bodyMedium` (14px regular, `#7F8C8D`).
- **Bordes redondeados**: Tarjetas y cards (12–16px), Botones (10–16px, `CustomButton` usa 10px), Inputs de texto (10–14px).
- **Accesibilidad**: Áreas táctiles mínimas de 48x48 dp (botones con altura mínima de 50dp).
- **Dependencias**: Usar únicamente paquetes ya declarados en `pubspec.yaml` (`provider`, `fluttertoast`, `image_picker`, `mobile_scanner`, `intl`, `cupertino_icons`).
