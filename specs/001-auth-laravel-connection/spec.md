# Spec 001 — Adaptación del circuito de autenticación a la API Laravel
Estado: implementada

## Contexto y objetivo
El proyecto ya está creado y funcionando: es una app Flutter operativa que hoy
se integra con un backend Spring Boot. Esta spec modifica el código existente
sobre la base de lo que ya funciona, sin reescribirlo desde cero.

El objetivo es adaptar el circuito de autenticación (inicio de sesión, registro
de tutores, recuperación de contraseña y cierre de sesión) y el manejo de
sesión/roles para conectarse con la nueva API REST en Laravel. De este modo,
tutores y personal podrán autenticarse, conservar su sesión entre usos de la
app, ser dirigidos al dashboard correcto según su rol y recibir errores claros
y uniformes.

La API Laravel se levanta en el puerto local 8000; la base de los endpoints es
`http://localhost:8000/api`.

## Usuarios
- Tutor (madre/padre/encargado): se registra, verifica su correo e inicia sesión.
- Personal (ADMINISTRATIVO) y Administración (ADMINISTRADOR): inician sesión.
- Cualquier persona interesada: puede registrarse e iniciar sesión en la app (como
  tutor); quien desee un rol alto lo solicita después al sistema.

## Historias de usuario
- HU-1. Como tutor, quiero iniciar sesión con mi correo y contraseña para acceder a mi dashboard de tutor.
- HU-2. Como personal de administración, quiero iniciar sesión para acceder al dashboard de secretaría.
- HU-3. Como tutor nuevo, quiero registrarme con mis datos y verificar mi correo con un código de 5 dígitos para activar mi cuenta.
- HU-4. Como usuario autenticado, quiero conservar mi sesión al cerrar la app para no iniciar sesión cada vez.
- HU-5. Como usuario autenticado, quiero cerrar sesión de forma segura para salir de mi cuenta.
- HU-6. Como usuario, quiero ver errores claros (mensaje general y por campo) para corregir mis datos.
- HU-7. Como usuario, quiero recuperar mi contraseña olvidada para volver a acceder a mi cuenta.

## Definiciones
- Sesión local: token de acceso y datos del usuario guardados de forma cifrada en el dispositivo.
- Rol efectivo: rol del usuario determinado priorizando la jerarquía ADMINISTRADOR > ADMINISTRATIVO > TUTOR.
- Respuesta estructurada: formato `{ data, message, errors }` devuelto por la API.
- Rol alto: rol ADMINISTRATIVO o ADMINISTRADOR (se obtiene mediante solicitud de cambio de rol, no en el registro).
- Contraseña válida: entre 8 y 16 caracteres, con al menos una mayúscula, una minúscula, un número y un carácter especial del conjunto `!@#$%^&*()?_,.-ñ`, y sin espacios (no se consideran emojis ni caracteres Unicode).
- Caché de registro: guardado local temporal (7 días) del `user_id` y el email tras el registro, para poder completar la verificación del correo en cualquier momento dentro de ese plazo.

## Requisitos funcionales
- RF-1. EL SISTEMA permite iniciar sesión únicamente con email y contraseña.
- RF-2. CUANDO el usuario inicia sesión con credenciales válidas, EL SISTEMA guarda la sesión localmente y lo redirige al dashboard según su rol efectivo.
- RF-3. SI las credenciales son inválidas, ENTONCES EL SISTEMA muestra el mensaje de error devuelto por el backend.
- RF-4. EL SISTEMA permite a cualquier persona registrarse en la app creando una cuenta de tutor (TUTOR) con: dni, cuil, nombre, apellido, email, contraseña (con confirmación), teléfono (opcional) y fecha de nacimiento.
- RF-5. CUANDO el registro es exitoso, EL SISTEMA conserva el `user_id` y el email en caché local durante 7 días y dirige al usuario a la pantalla de verificación de correo por código de 5 dígitos.
- RF-6. EL SISTEMA permite verificar el correo con el código de 5 dígitos y, una vez verificada la cuenta, redirige al login.
- RF-7. EL SISTEMA permite reenviar el código de verificación usando el email registrado conservado en caché.
- RF-8. SI el código de verificación es inválido o expiró, ENTONCES EL SISTEMA muestra un error y permite reintentar o reenviar el código.
- RF-9. EL SISTEMA muestra en la vista de bienvenida los botones de iniciar sesión y registrarse, junto con un enlace para recuperar la contraseña. En la vista de inicio de sesión, el enlace de recuperación aparece por encima del de registrarse; en la vista de registro, un enlace para iniciar sesión.
- RF-10. CUANDO el usuario indica su email para recuperar la contraseña, EL SISTEMA envía un código de recuperación a ese correo.
- RF-11. EL SISTEMA permite ingresar el código de recuperación y una nueva contraseña (con confirmación), arrastrando el email del paso anterior, y, una vez restablecida, redirige al login.
- RF-12. SI el código de recuperación es inválido o expiró, ENTONCES EL SISTEMA muestra un error y permite reintentar o reenviar el código.
- RF-13. EL SISTEMA normaliza el rol recibido (con o sin prefijo ROLE_) y, si llegaran múltiples roles, determina el rol efectivo priorizando ADMINISTRADOR > ADMINISTRATIVO > TUTOR.
- RF-14. CUANDO el usuario está autenticado, EL SISTEMA redirige al dashboard de tutor si su rol efectivo es TUTOR y al de secretaría si es ADMINISTRATIVO o ADMINISTRADOR.
- RF-15. EL SISTEMA muestra en el menú de navegación solo las opciones habilitadas para el rol efectivo del usuario.
- RF-16. CUANDO la app se abre con una sesión local guardada, EL SISTEMA la valida contra el backend; SI `/auth/me` responde 200, EL SISTEMA restaura la sesión y entra al dashboard según el rol.
- RF-17. SI la sesión guardada no es válida, ENTONCES EL SISTEMA elimina la sesión local y muestra la vista de bienvenida.
- RF-18. CUANDO el usuario cierra sesión, EL SISTEMA la invalida en el backend y, aun si esa petición falla, limpia la sesión local y redirige al login.
- RF-19. EL SISTEMA presenta los errores de la API mediante un mensaje general y, en los formularios, los errores específicos por campo (se muestran ambos; el error por campo no reemplaza al mensaje general).
- RF-20. SI una petición autenticada responde 401, ENTONCES EL SISTEMA trata la sesión como expirada, limpia la sesión local y redirige a la vista de bienvenida.
- RF-21. EL SISTEMA valida que la contraseña cumpla la política de contraseña válida: entre 8 y 16 caracteres, al menos una mayúscula, una minúscula, un número y un carácter especial del conjunto `!@#$%^&*()?_,.-ñ`, y sin espacios.
- RF-22. EL SISTEMA exige confirmar la contraseña (ingresarla dos veces) en el registro y en la recuperación de contraseña; SI ambas coinciden, EL SISTEMA envía la contraseña confirmada al backend.
- RF-23. SI la contraseña no cumple la política o las contraseñas no coinciden, ENTONCES EL SISTEMA muestra un error de validación por campo y no envía la petición al backend.
- RF-24. SI el email indicado para recuperar la contraseña no existe o no está validado, ENTONCES EL SISTEMA muestra el error devuelto por el backend en pantalla.
- RF-25. EL SISTEMA valida el teléfono solo si se ingresa: máximo 11 caracteres y únicamente números.
- RF-26. EL SISTEMA no permite una fecha de nacimiento inválida o futura en el registro.
- RF-27. SI no hay un registro pendiente asociado al email, ENTONCES EL SISTEMA no permite reenviar el código de verificación.

## Requisitos no funcionales
- RNF-1. La sesión local se guarda cifrada y no se imprimen ni registran en logs tokens, contraseñas ni cuerpos de respuesta con datos personales.
- RNF-2. Toda respuesta del backend se interpreta con el contrato `{ data, message, errors }`, tolerando respuestas vacías.
- RNF-3. El cambio cumple la verificación obligatoria: 0 errores nuevos en `flutter analyze`, tests en verde y `MEMORY.md` actualizado.

## Casos límite
- Token expirado al abrir la app.
- Código de verificación o de recuperación incorrecto o vencido.
- Email ya registrado (error por campo).
- DNI o CUIL duplicados en el registro (error por campo).
- Login con cuenta no verificada (error del backend).
- Teléfono omitido en el registro (es opcional).
- Teléfono con más de 11 caracteres o con caracteres no numéricos.
- Fecha de nacimiento inválida o futura.
- Contraseña que no cumple la política (longitud, mayúscula, minúscula, número, carácter especial del conjunto definido o con espacios).
- Contraseñas que no coinciden en la confirmación.
- Cierre de sesión sin conexión a internet.
- Respuesta del backend con cuerpo vacío.
- Un único rol (hoy el backend devuelve `role`); defensa ante prefijo `ROLE_`.
- Usuario dado de baja lógica (401 al validar la sesión).
- Sesión local corrupta o ilegible (se limpia y se va al login).
- Expiración de la caché de registro (7 días).
- Reenviar código de verificación sin registro pendiente.
- Cuenta ya verificada que reintenta verificar, y contraseña nueva idéntica a la anterior: lo maneja el backend.

## Fuera de alcance
- Solicitud de cambio de rol (`role-request`): los roles altos se obtienen a través de este flujo, que se cubrirá en una spec posterior.
- Completar perfil de tutor (ocupación/nivel educativo).
- Enumeración exacta de las opciones del `AppDrawer` según rol (futura spec).
- Módulos de alumnos, cursos, inscripciones, notificaciones y reportes.

## Criterios de finalización
- El usuario puede registrarse, verificar su correo e iniciar sesión contra Laravel.
- El usuario puede recuperar su contraseña olvidada y volver a iniciar sesión.
- La contraseña se valida (política) y se confirma en el registro y en la recuperación.
- El teléfono (si se completa) y la fecha de nacimiento se validan.
- El `user_id` y el email se conservan 7 días para permitir la verificación posterior.
- El usuario conserva la sesión al cerrar y reabrir la app.
- El usuario es redirigido al dashboard correcto según su rol.
- El cierre de sesión invalida el token y limpia la sesión local.
- Los errores de validación se muestran de forma clara y uniforme.

## Dudas abiertas
- Ninguna.
