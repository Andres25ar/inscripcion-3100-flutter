# Tareas 001 — Adaptación del circuito de autenticación a la API Laravel

Spec: `spec.md` (aprobada) · Plan: `plan.md`.
En orden de dependencia. Para lógica pura: tests primero, luego código, test en verde.

## Fase 1 — Base y núcleo
- [x] **T1. Agregar `flutter_secure_storage` a `pubspec.yaml`.** RF-16, RF-17, RNF-1
  - Hecho cuando: la dependencia está en `dependencies` y `flutter pub get` termina sin errores.

- [x] **T2. Apuntar `ApiConfig.host` a Laravel.** D2 (todas las RF)
  - Hecho cuando: `host` es `http://localhost:8000/api` y `flutter analyze` no agrega errores.

- [x] **T3. Crear `ApiException` (`message` + `errors` + flag 401).** RF-19, RF-20
  - Hecho cuando: expone `message`, `errors` (Map<String, List<String>>) e `isUnauthorized`; compila.

- [x] **T4. Refactorizar `_handleResponse` en `ApiClient`.** RF-19, RF-20, RNF-2, Constitución #5
  - Hecho cuando: tolera 204/cuerpo vacío, no imprime el body y lanza `ApiException` (con flag 401); `flutter analyze` sin errores nuevos.

- [x] **T5. Crear `SessionStorageService` (guardar/leer/borrar token+usuario).** RF-2, RF-16, RF-17, RF-18, RNF-1
  - Hecho cuando: implementa `save`, `load` y `clear` sobre `flutter_secure_storage`; compila.

- [x] **T6. Crear `RegistrationCacheService` y `isRegistrationCacheValid` (7 días).** RF-5, RF-7
  - Hecho cuando: guarda/lee/borra `{ user_id, email, registered_at }`; test unit en verde para vigencia dentro y fuera de los 7 días.

## Fase 2 — Lógica pura (tests primero)
- [x] **T7. Implementar `Validators.password` (política) y `confirmPassword`.** RF-21, RF-22, RF-23
  - Hecho cuando: tests unit en verde para 8-16, una mayúscula, una minúscula, un número, un especial del conjunto `!@#$%^&*()?_,.-ñ`, sin espacios e igualdad de confirmación.

- [x] **T8. Implementar `Validators.telefono` y `Validators.fecha`.** RF-25, RF-26
  - Hecho cuando: tests unit en verde para teléfono (vacío pasa; ≤11 dígitos y solo números) y fecha (formato `YYYY-MM-DD`, no futura).

- [x] **T9. Implementar `resolveEffectiveRole(roles)`.** RF-13, Constitución #4
  - Hecho cuando: tests unit en verde para prefijo `ROLE_`, mayúsculas y prioridad ADMINISTRADOR > ADMINISTRATIVO > TUTOR.

## Fase 3 — Modelos (fromJson/toJson manuales)
- [x] **T10. Crear `UserModel` (role singular → lista).** RF-2, RF-13
  - Hecho cuando: tests unit en verde parseando `role` (string) y `roles` (array); expone id, name, lastname, email, roles, user_phone, birthdate.

- [x] **T11. Adaptar `AuthResponseModel` (token + user).** RF-2, RF-16
  - Hecho cuando: `fromJson` mapea `{ data: { token, user } }`; test unit en verde.

- [x] **T12. Adaptar `LoginRequestModel` a `email`.** RF-1
  - Hecho cuando: `toJson` produce `{ email, password }`; compila.

- [x] **T13. Adaptar `RegisterRequestModel` (campos Laravel, `user_phone` opcional).** RF-4
  - Hecho cuando: `toJson` produce `{ dni, cuil, name, lastname, email, password, user_phone?, birthdate }`; test unit en verde.

- [x] **T14. Crear request models de verificación/recuperación.** RF-6, RF-7, RF-10, RF-11
  - Hecho cuando: `verify_email`, `resend_code`, `forgot_password` y `reset_password` con `toJson` correcto; compilan.

## Fase 4 — Servicio y proveedor
- [x] **T15. Implementar métodos de `AuthService`.** RF-1..RF-12, RF-16, RF-18, RF-24, RF-27
  - Hecho cuando: expone `login`, `register` (devuelve `user_id`), `verifyEmail`, `resendCode`, `forgotPassword`, `resetPassword`, `me`, `logout` usando `ApiClient`; compila.

- [x] **T16. Actualizar `AuthProvider`: login/register con persistencia, rol efectivo, errores y caché.** RF-2, RF-3, RF-4, RF-5, RF-13, RF-19
  - Hecho cuando: `login` persiste sesión y expone rol efectivo; `register` guarda la caché de registro; errores disponibles como `message` + `errors` por campo.

- [x] **T17. Actualizar `AuthProvider`: `restoreSession`, manejo de 401 y `logout`.** RF-16, RF-17, RF-18, RF-20
  - Hecho cuando: `restoreSession` valida con `/auth/me` (200 restaura, 401 limpia); `logout` llama a la API y siempre limpia lo local.

## Fase 5 — Rutas, tema y UI
- [x] **T18. Registrar nuevas rutas en `AppRoutes`.** RF-5, RF-9, RF-10, RF-11, RF-16
  - Hecho cuando: existen `/verify-email`, `/forgot-password`, `/reset-password` y `/splash` con sus builders.

- [x] **T19. Definir color de enlace azul en `AppTheme`.** RF-9, Constitución #7
  - Hecho cuando: `AppTheme` expone un color de enlace azul; `flutter analyze` sin errores nuevos.

- [x] **T20. Poner `/splash` como ruta inicial en `main.dart`.** RF-16, RF-17
  - Hecho cuando: la app arranca en `SplashPage`.

- [x] **T21. Crear `SplashPage`.** RF-16, RF-17
  - Hecho cuando: llama a `restoreSession()` y navega al dashboard (según rol) o a bienvenida.

- [x] **T22. Actualizar `WelcomePage`.** RF-9
  - Hecho cuando: muestra botones "Iniciar sesión" y "Registrarse" + enlace "¿Olvidaste tu contraseña?" que navegan a `/login`, `/register` y `/forgot-password`.

- [x] **T23. Actualizar `LoginPage`.** RF-1, RF-3, RF-9, RF-14, RF-19
  - Hecho cuando: solo email, enlace de recuperación arriba de "Crear cuenta", redirección por rol efectivo y errores por campo.

- [x] **T24. Actualizar `RegisterPage`.** RF-4, RF-9, RF-21, RF-22, RF-23, RF-25, RF-26
  - Hecho cuando: campos Laravel + confirmación + enlace "Iniciar sesión"; valida teléfono/fecha; al registrarse navega a verificación.

- [x] **T25. Crear `VerifyEmailPage`.** RF-5, RF-6, RF-7, RF-8, RF-27
  - Hecho cuando: código de 5 dígitos + reenviar (usa caché); al verificar navega al login; no reenvía si no hay registro pendiente. Incluye widget smoke test del error ante código inválido.

- [x] **T26. Crear `ForgotPasswordPage`.** RF-10, RF-24
  - Hecho cuando: ingresa email, llama a `forgot-password`, muestra el error si el email no existe y navega a reset.

- [x] **T27. Crear `ResetPasswordPage`.** RF-11, RF-12, RF-21, RF-22, RF-23
  - Hecho cuando: código + nueva contraseña + confirmación (arrastra el email del paso anterior); al restablecer navega al login.

- [x] **T28. Actualizar `AppDrawer` (ítems por rol y rename `name`/`lastname`).** RF-15, D9
  - Hecho cuando: muestra ítems según rol efectivo y usa `name`/`lastname` en el encabezado.

## Fase 6 — Tests y verificación
- [x] **T29. Reparar `test/widget_test.dart`.** RNF-3
  - Hecho cuando: `flutter test` no falla por la plantilla rota del contador.

- [x] **T30. Verificación final.** RNF-3
  - Hecho cuando: `flutter analyze` con 0 errores nuevos, `flutter test` en verde y `MEMORY.md` actualizado.
