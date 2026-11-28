# Plan 001 — Adaptación del circuito de autenticación a la API Laravel

Spec asociada: `spec.md` (aprobada). Este plan cubre los RF-1 a RF-27 y los RNF-1 a RNF-3.

## 1. Decisiones técnicas justificadas

- D1. **Persistencia cifrada con `flutter_secure_storage`** (RF-16/17, RNF-1).
  - Guarda token + datos del usuario en Keychain/Keystore.
  - Alternativas descartadas: `shared_preferences` (texto plano, choca con RNF-1);
    sesión solo en memoria (no cumple HU-4). Aprobado por el usuario (Constitución #8).

- D2. **Base URL Laravel** (todas las RF).
  - `ApiConfig.host` → `http://localhost:8000/api` (sin `/v1`).
  - Nota: en emulador Android se usa `http://10.0.2.2:8000/api`. Un único punto de configuración.
  - Alternativa descartada: conservar Spring Boot `/api/v1`.

- D3. **Contrato `{ data, message, errors }` con excepción tipada** (RF-19, RNF-2).
  - `_handleResponse` tolera cuerpo vacío (204), no imprime el body (Constitución #5) y lanza
    una excepción tipada con `message` y `errors` (mapa campo → lista de mensajes).
  - Alternativa descartada: devolver `{success, data/message}` (pierde los errores por campo).

- D4. **401 = sesión expirada, centralizado** (RF-20).
  - `ApiClient` lanza `UnauthorizedException`; `AuthProvider` la captura, limpia la sesión y
    redirige al login.
  - Alternativa descartada: manejar 401 en cada pantalla (duplica lógica).

- D5. **Rol efectivo por prioridad, función pura** (RF-13/14/15, Constitución #4).
  - `resolveEffectiveRole(roles)` normaliza (quita prefijo `ROLE_`, mayúsculas) y devuelve
    ADMINISTRADOR > ADMINISTRATIVO > TUTOR. El backend hoy devuelve un único `role`, que el
    modelo normaliza a lista; la prioridad queda como defensa a futuro.
  - Alternativa descartada: `roles.first` (no soporta multi-rol).

- D6. **Pantalla de arranque para restaurar sesión** (RF-16/17).
  - Un `SplashPage` llama a `restoreSession()` (200 de `/auth/me` = válida) y enruta a
    dashboard o a bienvenida.
  - Alternativa descartada: arrancar en bienvenida y validar después (parpadeo).

- D7. **Registro → verificación con caché de 7 días** (RF-5/6/7/8).
  - `register` devuelve `user_id`; la app guarda `{ user_id, email, registered_at }` en caché
    segura durante 7 días para verificar en cualquier momento. La confirmación de contraseña se
    valida en cliente y solo se envía una al backend.
  - Alternativa descartada: `user_id` solo en memoria (no sobrevive a reiniciar la app).

- D8. **Contrato real de `login`/`me` (confirmado)** (RF-2/13/16).
  - `login` → `{ data: { token, user } }`; `user` trae `id`, `name`, `lastname`, `email`,
    `role` (singular), `user_phone`, `birthdate`, timestamps. `/auth/me` devuelve el mismo
    `user` (sin token) y se usa para validar/refrescar la sesión.

- D9. **Renombre de campos de nombre** (RF-15 y UI existente).
  - El backend usa `name`/`lastname`; se actualizan modelo y vistas que hoy leen
    `firstName`/`lastName` (p. ej. `AppDrawer`).

- D10. **Pantallas previas al login y enlaces azules** (RF-9, Constitución #7 actualizada).
  - Las pantallas nuevas (bienvenida, login, registro, verificar, olvidé contraseña, reset,
    splash) son previas al login: no usan `CustomAppBar` ni `AppDrawer`.
  - Se define un color de enlace azul en `AppTheme.*` y se usa en todos los enlaces.
  - Alternativa descartada: literales azules sueltos (viola #7) o `AppDrawer` sin sesión.

## 2. Archivos a crear/modificar

### Dependencias
- `pubspec.yaml` (modificar): agregar `flutter_secure_storage`. [RF-16/17, HU-4]

### core/
- `lib/core/api/api_config.dart` (modificar): host Laravel. [todas]
- `lib/core/api/api_exception.dart` (crear): excepción con `message` + `errors`. [RF-19]
- `lib/core/api/api_client.dart` (modificar): `_handleResponse` (204, sin `print`, excepciones
  tipadas, `UnauthorizedException`). [RF-19/20, RNF-2, Constitución #5]
- `lib/core/services/session_storage_service.dart` (crear): token+usuario cifrados. [RF-2/16/17/18, RNF-1]
- `lib/core/services/registration_cache_service.dart` (crear): caché de `user_id`/email 7 días. [RF-5/7]
- `lib/core/validators/validator.dart` (modificar): contraseña (política+confirmación),
  teléfono (≤11, numérico), fecha (formato, no futura). [RF-21/22/23/25/26]

### data/models/auth/
- `auth_response_model.dart` (modificar): `token` + `user`. [RF-2/16]
- `user_model.dart` (crear): id, name, lastname, email, `role`→lista, user_phone, birthdate. [RF-13]
- `login_request_model.dart` (modificar): `email`. [RF-1]
- `register_request_model.dart` (modificar): campos Laravel; `user_phone` opcional. [RF-4]
- `verify_email_request_model.dart` (crear). [RF-6]
- `resend_code_request_model.dart` (crear). [RF-7]
- `forgot_password_request_model.dart` (crear). [RF-10]
- `reset_password_request_model.dart` (crear). [RF-11]

### data/services/
- `auth_service.dart` (modificar): `login`, `register`, `verifyEmail`, `resendCode`,
  `forgotPassword`, `resetPassword`, `me`, `logout`. [RF-1..12, 16, 18, 24, 27]

### data/providers/
- `auth_provider.dart` (modificar): persistencia, `restoreSession`, `logout`, rol efectivo,
  errores por campo, guardado de caché de registro. [RF-2/5/13/16/17/18/19/20]

### config/
- `lib/config/routes/app_routes.dart` (modificar): `/verify-email`, `/forgot-password`,
  `/reset-password`, `/splash`. [RF-5/9/10/11, 16]
- `lib/config/theme/app_theme.dart` (modificar): color de enlace azul. [RF-9, Constitución #7]

### presentation/
- `splash_page.dart` (crear): restaura sesión. [RF-16/17]
- `welcome_page.dart` (modificar): botones "Iniciar sesión" y "Registrarse" + enlace de
  recuperación. [RF-9]
- `login_page.dart` (modificar): solo email, enlace recuperación (arriba de "Crear cuenta"),
  redirección por rol efectivo, errores por campo. [RF-1/3/9/14/19]
- `register_page.dart` (modificar): campos Laravel + confirmación + enlace "Iniciar sesión",
  navega a verificación. [RF-4/9/21/22/23/25/26]
- `verify_email_page.dart` (crear): código 5 dígitos + reenviar (usa caché). [RF-5/6/7/8/27]
- `forgot_password_page.dart` (crear): email, muestra error si no existe. [RF-10/24]
- `reset_password_page.dart` (crear): código + nueva contraseña + confirmación (arrastra email).
  [RF-11/12/21/22/23]
- `app_drawer.dart` (modificar): ítems por rol + rename `name`/`lastname`. [RF-15, D9]
- `main.dart` (modificar): ruta inicial `/splash`. [RF-16/17]

### test/
- `test/widget_test.dart` (reparar): reemplazar plantilla rota. [RNF-3]

## 3. Funciones de lógica pura (testeables sin UI ni red)

- `Validators.password(value)` → política (8-16, mayúscula, minúscula, número, especial del
  conjunto `!@#$%^&*()?_,.-ñ`, sin espacios). [RF-21]
- `Validators.confirmPassword(password, confirmation)` → igualdad. [RF-22/23]
- `Validators.telefono(value)` → opcional; si se ingresa, ≤11 dígitos y solo números. [RF-25]
- `Validators.fecha(value)` → formato `YYYY-MM-DD` y no futura. [RF-26]
- `resolveEffectiveRole(List<String> roles)` → rol con prioridad, normalizando prefijo `ROLE_`. [RF-13]
- `isRegistrationCacheValid(registeredAt, now)` → true si han pasado menos de 7 días. [RF-5]
- `UserModel.fromJson()` → parsea `role` (string) a lista y el resto. [RF-2/13]
- `AuthResponseModel.fromJson()` → `token` + `user`. [RF-2/16]
- `RegisterRequestModel.toJson()` → `{ dni, cuil, name, lastname, email, password, user_phone?, birthdate }`. [RF-4]

## 4. Estrategia de tests

- Unit: `Validators.password` y `confirmPassword` (longitud, mayúscula, minúscula, número,
  especial del conjunto, espacios, no coincidencia). [RF-21/22/23]
- Unit: `Validators.telefono` (vacío, ≤11, no numérico) y `Validators.fecha` (formato, futura). [RF-25/26]
- Unit: `resolveEffectiveRole` (prefijo `ROLE_`, mayúsculas, prioridad). [RF-13]
- Unit: `isRegistrationCacheValid` (dentro/fuera de los 7 días). [RF-5]
- Unit: `UserModel.fromJson` con `role` singular y con `roles` array. [RF-2/13]
- Unit: `toJson`/`fromJson` de modelos (mapeo Laravel, teléfono opcional, sobre `{ data, message, errors }`). [RF-2/4/13]
- Unit: `_handleResponse` (204/cuerpo vacío, error con `errors`). [RF-19, RNF-2]
- Widget (smoke): pantalla de verificación muestra error ante código inválido. [RF-8]
- Reparar `test/widget_test.dart` para que `flutter test` esté en verde. [RNF-3]

## 5. Cobertura de RF

| RF | Cobertura |
|----|-----------|
| RF-1, RF-3 | `login_request_model`, `login_page` |
| RF-2, RF-16, RF-17 | `session_storage_service`, `auth_provider.restoreSession`, `splash_page`, `main` |
| RF-4 | `register_request_model`, `register_page` |
| RF-5, RF-7 | `registration_cache_service`, `auth_provider`, `verify_email_page` |
| RF-6, RF-8 | `verify_email_page`, `auth_service` |
| RF-9 | `welcome_page`, `login_page`, `register_page`, `app_theme` |
| RF-10 | `forgot_password_page`, `auth_service` |
| RF-11, RF-12 | `reset_password_page`, `auth_service` |
| RF-13, RF-14 | `user_model`, `resolveEffectiveRole`, `login_page` |
| RF-15 | `app_drawer` |
| RF-18 | `auth_provider.logout`, `auth_service` |
| RF-19 | `api_exception`, `api_client`, formularios |
| RF-20 | `api_client`, `auth_provider` |
| RF-21, RF-22, RF-23 | `validator`, `register_page`, `reset_password_page` |
| RF-24 | `forgot_password_page`, `auth_service` |
| RF-25, RF-26 | `validator`, `register_page` |
| RF-27 | `verify_email_page`, `auth_service` |
| RNF-1 | `session_storage_service`, `api_client` (sin `print`) |
| RNF-2 | `api_client._handleResponse` |
| RNF-3 | tests + `flutter analyze` |
