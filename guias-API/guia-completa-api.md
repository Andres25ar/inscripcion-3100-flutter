# Guía Completa de la API — Rutas, Métodos, Códigos HTTP y Esquemas JSON

**Base URL:** `http://localhost:8000/api`  
**Autenticación general:** Cabecera `Authorization: Bearer <token_jwt>` (excepto rutas públicas de autenticación).  
**Formato de respuestas:** Envelope estándar `{ data, message, errors }` con atributos en `camelCase` y marcas de tiempo en formato ISO 8601.

---

## Índice de Módulos

1. [Autenticación (`/api/auth`)](#1-autenticación-apiauth)
2. [Perfil y Solicitudes de Rol (`/api/profile`, `/api/role-request`)](#2-perfil-y-solicitudes-de-rol-apiprofile-apirole-request)
3. [Usuarios y Personal (`/api/users`)](#3-usuarios-y-personal-apiusers)
4. [Cursos (`/api/courses`)](#4-cursos-apicourses)
5. [Alumnos (`/api/students`)](#5-alumnos-apistudents)
6. [Inscripciones (`/api/registrations`)](#6-inscripciones-apiregistrations)
7. [Notificaciones (`/api/notifications`)](#7-notificaciones-apinotifications)
8. [Reportes Descargables (`/api/reports`, `/api/registrations/{id}/form`)](#8-reportes-descargables-apireports-apiregistrationsidform)

---

## 1. Autenticación (`/api/auth`)

### 1.1 Registrar usuario (Tutor)
- **Ruta:** `/api/auth/register`
- **Método:** `POST`
- **Acceso:** Público
- **Códigos HTTP:** `201 Created`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "dni": "string (7-8 dígitos, max:20, obligatorio)",
  "cuil": "string (11 dígitos, max:20, obligatorio)",
  "name": "string (max:100, obligatorio)",
  "lastname": "string (max:100, obligatorio)",
  "email": "string (email único, obligatorio)",
  "password": "string (min:8 caracteres, obligatorio)",
  "birthdate": "string (formato YYYY-MM-DD, obligatorio)",
  "user_phone": "string (max:20, opcional/nullable)"
}
```
- **JSON de Respuesta (201 Created):**
```json
{
  "data": {
    "id": "uuid",
    "name": "string",
    "lastname": "string",
    "email": "string",
    "role": "TUTOR",
    "birthdate": "YYYY-MM-DD",
    "user_phone": "string|null",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  },
  "message": "Usuario registrado correctamente. Revisa tu correo para verificar tu cuenta."
}
```

---

### 1.2 Verificar correo electrónico
- **Ruta:** `/api/auth/verify-email`
- **Método:** `POST`
- **Acceso:** Público
- **Códigos HTTP:** `200 OK`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "user_id": "uuid (obligatorio)",
  "code": "string (exactamente 5 dígitos, obligatorio)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "message": "Correo verificado correctamente."
}
```

---

### 1.3 Reenviar código de verificación
- **Ruta:** `/api/auth/resend-code`
- **Método:** `POST`
- **Acceso:** Público
- **Códigos HTTP:** `200 OK`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "email": "string (email registrado, obligatorio)",
  "type": "REGISTRAR | RECUPERAR (obligatorio)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "message": "Código reenviado correctamente."
}
```

---

### 1.4 Iniciar sesión (Login)
- **Ruta:** `/api/auth/login`
- **Método:** `POST`
- **Acceso:** Público
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "email": "string (email, obligatorio)",
  "password": "string (obligatorio)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "token": "string (JWT stateless 24h)",
    "user": {
      "id": "uuid",
      "name": "string",
      "lastname": "string",
      "email": "string",
      "role": "TUTOR | ADMINISTRATIVO | ADMINISTRADOR",
      "user_phone": "string|null",
      "birthdate": "YYYY-MM-DD",
      "occupation": "string|null",
      "education_level": "string|null",
      "email_verified_at": "2026-11-23T20:00:00Z|null",
      "created_at": "2026-11-23T20:00:00Z",
      "updated_at": "2026-11-23T20:00:00Z"
    }
  },
  "message": "Inicio de sesión exitoso."
}
```

---

### 1.5 Solicitar recuperación de contraseña
- **Ruta:** `/api/auth/forgot-password`
- **Método:** `POST`
- **Acceso:** Público
- **Códigos HTTP:** `200 OK`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "email": "string (email registrado, obligatorio)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "message": "Se ha enviado un código de recuperación a tu correo."
}
```

---

### 1.6 Restablecer contraseña con código
- **Ruta:** `/api/auth/reset-password`
- **Método:** `POST`
- **Acceso:** Público
- **Códigos HTTP:** `200 OK`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "email": "string (email registrado, obligatorio)",
  "code": "string (exactamente 5 dígitos, obligatorio)",
  "password": "string (min:8 caracteres, obligatorio)",
  "password_confirmation": "string (obligatorio, debe coincidir con password)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "message": "Contraseña restablecida correctamente."
}
```

---

### 1.7 Cerrar sesión (Logout)
- **Ruta:** `/api/auth/logout`
- **Método:** `POST`
- **Acceso:** Autenticado (`auth.jwt`)
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "message": "Sesión cerrada correctamente."
}
```

---

### 1.8 Consultar usuario autenticado actual
- **Ruta:** `/api/auth/me`
- **Método:** `GET`
- **Acceso:** Autenticado (`auth.jwt`)
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "name": "string",
    "lastname": "string",
    "email": "string",
    "role": "TUTOR | ADMINISTRATIVO | ADMINISTRADOR",
    "user_phone": "string|null",
    "birthdate": "YYYY-MM-DD",
    "occupation": "string|null",
    "education_level": "string|null",
    "email_verified_at": "2026-11-23T20:00:00Z|null",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  },
  "message": "Usuario autenticado."
}
```

---

## 2. Perfil y Solicitudes de Rol (`/api/profile`, `/api/role-request`)

### 2.1 Actualizar perfil laboral/educativo del Tutor
- **Ruta:** `/api/profile/tutor`
- **Método:** `PUT`
- **Acceso:** `TUTOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "occupation": "string (max:100, obligatorio)",
  "education_level": "Primaria Incompleta | Primaria Completa | Secundaria Incompleta | Secundaria Completa | Terciario/Universitario Incompleto | Terciario/Universitario Completo | Posgrado (obligatorio)",
  "user_phone": "string (max:20, opcional/nullable)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "name": "string",
    "lastname": "string",
    "email": "string",
    "role": "TUTOR",
    "user_phone": "string|null",
    "birthdate": "YYYY-MM-DD",
    "occupation": "string",
    "education_level": "string",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  },
  "message": "Perfil actualizado correctamente."
}
```

---

### 2.2 Solicitar cambio de rol
- **Ruta:** `/api/role-request`
- **Método:** `POST`
- **Acceso:** Autenticado excepto `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "requested_role": "TUTOR | ADMINISTRATIVO | ADMINISTRADOR (obligatorio)",
  "reason": "string (max:500, obligatorio)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "message": "Solicitud de cambio de rol enviada correctamente."
}
```

---

## 3. Usuarios y Personal (`/api/users`)

### 3.1 Directorio de personal (Staff)
- **Ruta:** `/api/users/staff`
- **Método:** `GET`
- **Acceso:** Cualquier usuario autenticado
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`
- **Parámetros de consulta (Query params):** `per_page` (integer, opcional, default: 15)
- **JSON de Respuesta para TUTOR (200 OK - Resumen):**
```json
{
  "data": [
    {
      "role": "ADMINISTRATIVO | ADMINISTRADOR",
      "name": "string",
      "lastname": "string"
    }
  ],
  "links": {
    "first": "string",
    "last": "string",
    "prev": "string|null",
    "next": "string|null"
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "per_page": 15,
    "to": 1,
    "total": 1
  }
}
```
- **JSON de Respuesta para ADMINISTRATIVO / ADMINISTRADOR (200 OK - Completo):**
```json
{
  "data": [
    {
      "id": "uuid",
      "role": "ADMINISTRATIVO | ADMINISTRADOR",
      "name": "string",
      "lastname": "string",
      "email": "string",
      "dni": "string",
      "cuil": "string",
      "user_phone": "string|null",
      "occupation": "string|null",
      "education_level": "string|null",
      "birthdate": "YYYY-MM-DD"
    }
  ],
  "links": { ... },
  "meta": { ... }
}
```

---

### 3.2 Listado general de usuarios paginado
- **Ruta:** `/api/users`
- **Método:** `GET`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`
- **Parámetros de consulta (Query params):**
  - `dni`: string numérico (opcional)
  - `cuil`: string numérico (opcional)
  - `name`: string (opcional)
  - `lastname`: string (opcional)
  - `email`: string (opcional)
  - `page`: integer (min: 1, opcional)
  - `per_page`: integer (min: 1, max: 100, opcional, default: 15)
- **JSON de Respuesta (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid",
      "role": "TUTOR | ADMINISTRATIVO | ADMINISTRADOR",
      "name": "string",
      "lastname": "string",
      "dni": "string",
      "cuil": "string",
      "email": "string"
    }
  ],
  "links": {
    "first": "string",
    "last": "string",
    "prev": "string|null",
    "next": "string|null"
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "per_page": 15,
    "to": 1,
    "total": 1
  }
}
```

---

### 3.3 Detalle de un usuario
- **Ruta:** `/api/users/{userId}`
- **Método:** `GET`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "role": "TUTOR | ADMINISTRATIVO | ADMINISTRADOR",
    "name": "string",
    "lastname": "string",
    "email": "string",
    "dni": "string",
    "cuil": "string",
    "user_phone": "string|null",
    "occupation": "string|null",
    "education_level": "string|null",
    "birthdate": "YYYY-MM-DD",
    "students": [
      {
        "id": "uuid",
        "studentDni": "string",
        "studentCuil": "string",
        "firstName": "string",
        "lastName": "string",
        "studentEmail": "string|null",
        "studentPhone": "string|null",
        "birthdate": "YYYY-MM-DD",
        "gender": "Masculino | Femenino | Otro",
        "birthplace": "string|null",
        "address": "string|null",
        "created_at": "2026-11-23T20:00:00Z",
        "updated_at": "2026-11-23T20:00:00Z"
      }
    ],
    "created_at": "2026-11-23T20:00:00Z (solo visible para ADMINISTRADOR)",
    "updated_at": "2026-11-23T20:00:00Z (solo visible para ADMINISTRADOR)",
    "email_verified_at": "2026-11-23T20:00:00Z|null (solo visible para ADMINISTRADOR)"
  }
}
```

---

### 3.4 Modificar rol de un usuario
- **Ruta:** `/api/users/{userId}/role`
- **Método:** `PUT`
- **Acceso:** `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "newRole": "TUTOR | ADMINISTRATIVO | ADMINISTRADOR (obligatorio)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "role": "TUTOR | ADMINISTRATIVO | ADMINISTRADOR",
    "name": "string",
    "lastname": "string",
    "email": "string",
    "dni": "string",
    "cuil": "string",
    "user_phone": "string|null",
    "occupation": "string|null",
    "education_level": "string|null",
    "birthdate": "YYYY-MM-DD"
  }
}
```

---

### 3.5 Baja lógica de un usuario
- **Ruta:** `/api/users/{userId}`
- **Método:** `DELETE`
- **Acceso:** `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `422 Unprocessable Entity`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "message": "Usuario eliminado correctamente."
}
```

---

## 4. Cursos (`/api/courses`)

### 4.1 Listado general de cursos (Administración)
- **Ruta:** `/api/courses`
- **Método:** `GET`
- **Acceso:** `TUTOR`, `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`
- **Parámetros de consulta (Query params):** `per_page` (integer, opcional, default: 15)
- **JSON de Respuesta (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid",
      "code": "string",
      "year": 2026,
      "studyYear": 1,
      "division": "1ra",
      "cycle": "basic | superior",
      "speciality": "basic | informatics | electronics",
      "shift": "morning | afternoon | night",
      "maxCapacity": 30,
      "currentCapacity": 0,
      "availablePlaces": 30,
      "pendingRequests": 0,
      "status": "active | inactive",
      "created_at": "2026-11-23T20:00:00Z",
      "updated_at": "2026-11-23T20:00:00Z"
    }
  ],
  "links": { ... },
  "meta": { ... }
}
```

---

### 4.2 Listado de cursos activos disponibles con cupo
- **Ruta:** `/api/courses/available`
- **Método:** `GET`
- **Acceso:** `TUTOR`, `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`
- **Parámetros de consulta (Query params):** `year` (integer, opcional, default: año actual)
- **JSON de Respuesta (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid",
      "code": "string",
      "year": 2026,
      "studyYear": 1,
      "division": "1ra",
      "cycle": "basic | superior",
      "speciality": "basic | informatics | electronics",
      "shift": "morning | afternoon | night",
      "maxCapacity": 30,
      "currentCapacity": 12,
      "availablePlaces": 18,
      "pendingRequests": 2,
      "status": "active",
      "created_at": "2026-11-23T20:00:00Z",
      "updated_at": "2026-11-23T20:00:00Z"
    }
  ]
}
```

---

### 4.3 Consultar un curso por ID
- **Ruta:** `/api/courses/{course}`
- **Método:** `GET`
- **Acceso:** `TUTOR`, `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "code": "string",
    "year": 2026,
    "studyYear": 1,
    "division": "1ra",
    "cycle": "basic | superior",
    "speciality": "basic | informatics | electronics",
    "shift": "morning | afternoon | night",
    "maxCapacity": 30,
    "currentCapacity": 5,
    "availablePlaces": 25,
    "pendingRequests": 1,
    "status": "active | inactive",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  }
}
```

---

### 4.4 Reporte de alumnos aceptados de un curso
- **Ruta:** `/api/courses/{course}/report`
- **Método:** `GET`
- **Acceso:** `TUTOR`, `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "header": {
    "courseDivision": "1º 1ra",
    "speciality": "basic",
    "year": 2026,
    "shift": "morning",
    "totalInscriptions": 28
  },
  "list": [
    {
      "orderNumber": 1,
      "lastname": "string",
      "firstname": "string",
      "dni": "string",
      "phone": "string|null",
      "email": "string|null"
    }
  ]
}
```

---

### 4.5 Crear un curso
- **Ruta:** `/api/courses/create`
- **Método:** `POST`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `201 Created`, `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "year": 2026,
  "studyYear": 1,
  "division": "string (max:10, obligatorio)",
  "cycle": "basic | superior (obligatorio)",
  "speciality": "basic | informatics | electronics (obligatorio)",
  "shift": "morning | afternoon | night (obligatorio)",
  "maxCapacity": 30,
  "status": "active | inactive (opcional, default: active)"
}
```
- **JSON de Respuesta (201 Created):**
```json
{
  "data": {
    "id": "uuid",
    "code": "string",
    "year": 2026,
    "studyYear": 1,
    "division": "string",
    "cycle": "string",
    "speciality": "string",
    "shift": "string",
    "maxCapacity": 30,
    "currentCapacity": 0,
    "availablePlaces": 30,
    "pendingRequests": 0,
    "status": "active",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  }
}
```

---

### 4.6 Actualizar un curso
- **Ruta:** `/api/courses/{course}`
- **Método:** `PUT` / `PATCH`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `422 Unprocessable Entity`
- **JSON de Solicitud (campos opcionales):**
```json
{
  "year": 2026,
  "studyYear": 1,
  "division": "string (max:10)",
  "cycle": "basic | superior",
  "speciality": "basic | informatics | electronics",
  "shift": "morning | afternoon | night",
  "maxCapacity": 35,
  "status": "active | inactive"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "code": "string",
    "year": 2026,
    "studyYear": 1,
    "division": "string",
    "cycle": "string",
    "speciality": "string",
    "shift": "string",
    "maxCapacity": 35,
    "currentCapacity": 10,
    "availablePlaces": 25,
    "pendingRequests": 0,
    "status": "active",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  }
}
```

---

### 4.7 Eliminar un curso (Soft delete)
- **Ruta:** `/api/courses/{course}`
- **Método:** `DELETE`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `204 No Content` (éxito sin cuerpo), `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `422 Unprocessable Entity` (si tiene inscripciones activas)
- **Solicitud:** Sin cuerpo.
- **Respuesta (204 No Content):** Sin contenido en el cuerpo.

---

### 4.8 Clonar un curso individual
- **Ruta:** `/api/courses/{course}/clone`
- **Método:** `POST`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `201 Created`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `422 Unprocessable Entity`
- **JSON de Solicitud (campos a sobreescribir):**
```json
{
  "year": 2027,
  "studyYear": 1,
  "division": "string",
  "cycle": "basic | superior",
  "speciality": "basic | informatics | electronics",
  "shift": "morning | afternoon | night",
  "maxCapacity": 30,
  "status": "active | inactive"
}
```
- **JSON de Respuesta (201 Created):**
```json
{
  "data": {
    "id": "uuid",
    "code": "string",
    "year": 2027,
    "studyYear": 1,
    "division": "string",
    "cycle": "string",
    "speciality": "string",
    "shift": "string",
    "maxCapacity": 30,
    "currentCapacity": 0,
    "availablePlaces": 30,
    "pendingRequests": 0,
    "status": "active",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  }
}
```

---

### 4.9 Ocultar un curso (desactivar)
- **Ruta:** `/api/courses/{course}/hide`
- **Método:** `PATCH`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`
- **JSON de Solicitud (opcional):**
```json
{
  "status": "inactive"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "code": "string",
    "status": "inactive",
    "year": 2026,
    "studyYear": 1,
    "division": "1ra",
    "cycle": "basic",
    "speciality": "basic",
    "shift": "morning",
    "maxCapacity": 30,
    "currentCapacity": 0,
    "availablePlaces": 30,
    "pendingRequests": 0,
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  }
}
```

---

### 4.10 Mostrar un curso oculto (activar)
- **Ruta:** `/api/courses/{course}/show`
- **Método:** `PATCH`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`
- **JSON de Solicitud (opcional):**
```json
{
  "status": "active"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "code": "string",
    "status": "active",
    "year": 2026,
    "studyYear": 1,
    "division": "1ra",
    "cycle": "basic",
    "speciality": "basic",
    "shift": "morning",
    "maxCapacity": 30,
    "currentCapacity": 0,
    "availablePlaces": 30,
    "pendingRequests": 0,
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  }
}
```

---

### 4.11 Clonar todos los cursos de un ciclo lectivo
- **Ruta:** `/api/courses/clone/{oldYear}`
- **Método:** `POST`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `201 Created`, `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`
- **Solicitud:** `{}` (sin cuerpo o payload vacío).
- **JSON de Respuesta (201 Created):**
```json
{
  "message": "Cursos clonados del año 2025 al año 2026",
  "cloned": 15,
  "courses": [
    {
      "id": "uuid",
      "code": "string",
      "year": 2026,
      "studyYear": 1,
      "division": "1ra",
      "cycle": "basic",
      "speciality": "basic",
      "shift": "morning",
      "maxCapacity": 30,
      "currentCapacity": 0,
      "availablePlaces": 30,
      "pendingRequests": 0,
      "status": "active",
      "created_at": "2026-11-23T20:00:00Z",
      "updated_at": "2026-11-23T20:00:00Z"
    }
  ]
}
```

---

## 5. Alumnos (`/api/students`)

### 5.1 Alumnos a cargo del Tutor autenticado
- **Ruta:** `/api/students/me`
- **Método:** `GET`
- **Acceso:** `TUTOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid",
      "studentDni": "string",
      "studentCuil": "string",
      "firstName": "string",
      "lastName": "string",
      "studentEmail": "string|null",
      "studentPhone": "string|null",
      "birthdate": "YYYY-MM-DD",
      "gender": "Masculino | Femenino | Otro",
      "birthplace": "string|null",
      "address": "string|null",
      "created_at": "2026-11-23T20:00:00Z",
      "updated_at": "2026-11-23T20:00:00Z"
    }
  ]
}
```

---

### 5.2 Registrar un nuevo alumno a cargo
- **Ruta:** `/api/students`
- **Método:** `POST`
- **Acceso:** `TUTOR`
- **Códigos HTTP:** `201 Created`, `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "studentDni": "string (7-8 dígitos, obligatorio)",
  "studentCuil": "string (11 dígitos, obligatorio)",
  "firstName": "string (max:100, obligatorio)",
  "lastName": "string (max:100, obligatorio)",
  "studentEmail": "string|null (email, opcional)",
  "studentPhone": "string|null (solo números, opcional)",
  "birthdate": "string (YYYY-MM-DD, obligatorio, fecha no futura)",
  "gender": "Masculino | Femenino | Otro (obligatorio)",
  "birthplace": "string|null (max:150, opcional)",
  "address": "string|null (opcional)"
}
```
- **JSON de Respuesta (201 Created):**
```json
{
  "data": {
    "id": "uuid",
    "studentDni": "string",
    "studentCuil": "string",
    "firstName": "string",
    "lastName": "string",
    "studentEmail": "string|null",
    "studentPhone": "string|null",
    "birthdate": "YYYY-MM-DD",
    "gender": "Masculino | Femenino | Otro",
    "birthplace": "string|null",
    "address": "string|null",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  }
}
```

---

### 5.3 Actualizar un alumno a cargo propio
- **Ruta:** `/api/students/{student}`
- **Método:** `PUT`
- **Acceso:** `TUTOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `422 Unprocessable Entity`
- **JSON de Solicitud (DNI y CUIL prohibidos):**
```json
{
  "firstName": "string (max:100, opcional)",
  "lastName": "string (max:100, opcional)",
  "studentEmail": "string|null (email, opcional)",
  "studentPhone": "string|null (solo números, opcional)",
  "birthdate": "string (YYYY-MM-DD, opcional)",
  "gender": "Masculino | Femenino | Otro (opcional)",
  "birthplace": "string|null (max:150, opcional)",
  "address": "string|null (opcional)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "studentDni": "string",
    "studentCuil": "string",
    "firstName": "string",
    "lastName": "string",
    "studentEmail": "string|null",
    "studentPhone": "string|null",
    "birthdate": "YYYY-MM-DD",
    "gender": "Masculino | Femenino | Otro",
    "birthplace": "string|null",
    "address": "string|null",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  }
}
```

---

### 5.4 Listado general de alumnos (Administración)
- **Ruta:** `/api/students`
- **Método:** `GET`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`
- **Parámetros de consulta (Query params):**
  - `studentDni`: string (opcional)
  - `studentCuil`: string (opcional)
  - `firstName`: string (opcional)
  - `lastName`: string (opcional)
  - `per_page`: integer (min: 1, max: 100, opcional, default: 15)
- **JSON de Respuesta (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid",
      "studentDni": "string",
      "studentCuil": "string",
      "firstName": "string",
      "lastName": "string",
      "studentEmail": "string|null",
      "studentPhone": "string|null",
      "birthdate": "YYYY-MM-DD",
      "gender": "Masculino | Femenino | Otro",
      "birthplace": "string|null",
      "address": "string|null",
      "created_at": "2026-11-23T20:00:00Z",
      "updated_at": "2026-11-23T20:00:00Z"
    }
  ],
  "links": { ... },
  "meta": { ... }
}
```

---

### 5.5 Consultar detalle de un alumno por ID
- **Ruta:** `/api/students/{student}`
- **Método:** `GET`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "studentDni": "string",
    "studentCuil": "string",
    "firstName": "string",
    "lastName": "string",
    "studentEmail": "string|null",
    "studentPhone": "string|null",
    "birthdate": "YYYY-MM-DD",
    "gender": "Masculino | Femenino | Otro",
    "birthplace": "string|null",
    "address": "string|null",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  }
}
```

---

### 5.6 Consultar tutor responsable de un alumno
- **Ruta:** `/api/students/{student}/tutor`
- **Método:** `GET`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "name": "string",
    "lastname": "string",
    "email": "string",
    "user_phone": "string|null"
  }
}
```

---

## 6. Inscripciones (`/api/registrations`)

### 6.1 Enviar nueva solicitud de inscripción (`PENDING`)
- **Ruta:** `/api/registrations`
- **Método:** `POST`
- **Acceso:** `TUTOR` (perfil completo con `occupation` y `education_level`)
- **Códigos HTTP:** `201 Created`, `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`
- **Content-Type:** `application/json` (sin archivos) o `multipart/form-data` (con certificados adjuntos)
- **Campos de Solicitud:**
```json
{
  "studentId": "uuid (obligatorio)",
  "idCourse": "uuid (obligatorio)",
  "relationship": "string (min:1, max:100, obligatorio)",
  "user_phone": "string (obligatorio si el perfil de tutor no tiene teléfono guardado; opcional si ya existe)",
  "institutionOfOrigin": "string|null (max:255, opcional)",
  "photoAuthorization": true,
  "healthProblem": false,
  "inclusionStudent": false,
  "contactImpediment": false,
  "legalProceedings": false,
  "healthProblemCertificate": "archivo binario PDF/JPG/PNG/WEBP <= 5MB (opcional)",
  "inclusionStudentCertificate": "archivo binario PDF/JPG/PNG/WEBP <= 5MB (opcional)",
  "contactImpedimentCertificate": "archivo binario PDF/JPG/PNG/WEBP <= 5MB (opcional)",
  "legalProceedingsCertificate": "archivo binario PDF/JPG/PNG/WEBP <= 5MB (opcional)"
}
```
- **JSON de Respuesta (201 Created):**
```json
{
  "data": {
    "id": "uuid",
    "status": "PENDING",
    "studentId": "uuid",
    "idCourse": "uuid",
    "proposedCourseId": null,
    "institutionOfOrigin": "string|null",
    "relationship": "string",
    "photoAuthorization": true,
    "healthProblem": false,
    "inclusionStudent": false,
    "contactImpediment": false,
    "legalProceedings": false,
    "hasHealthProblemCertificate": false,
    "hasInclusionStudentCertificate": false,
    "hasContactImpedimentCertificate": false,
    "hasLegalProceedingsCertificate": false,
    "reassignmentReason": null,
    "observations": null,
    "pendingSubjects": null,
    "missingDocumentation": null,
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  }
}
```

---

### 6.2 Bandeja de trámites propia del Tutor
- **Ruta:** `/api/registrations/me`
- **Método:** `GET`
- **Acceso:** `TUTOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`
- **Parámetros de consulta (Query params):**
  - `sort`: `recent | oldest` (opcional, default: recent)
  - `page`: integer (min: 1, opcional)
  - `per_page`: integer (min: 1, max: 100, opcional, default: 15)
- **JSON de Respuesta (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid",
      "status": "PENDING | APPROVED | REJECTED | OBSERVED | PROPOSED_REASSIGNMENT",
      "studentId": "uuid",
      "idCourse": "uuid",
      "proposedCourseId": "uuid|null",
      "institutionOfOrigin": "string|null",
      "relationship": "string",
      "photoAuthorization": true,
      "healthProblem": false,
      "inclusionStudent": false,
      "contactImpediment": false,
      "legalProceedings": false,
      "hasHealthProblemCertificate": false,
      "hasInclusionStudentCertificate": false,
      "hasContactImpedimentCertificate": false,
      "hasLegalProceedingsCertificate": false,
      "reassignmentReason": "string|null",
      "observations": "string|null",
      "pendingSubjects": null,
      "missingDocumentation": null,
      "student": {
        "id": "uuid",
        "studentCuil": "string",
        "firstName": "string",
        "lastName": "string"
      },
      "course": {
        "id": "uuid",
        "code": "string",
        "year": 2026,
        "studyYear": 1,
        "division": "1ra",
        "cycle": "basic",
        "shift": "morning",
        "speciality": "basic"
      },
      "proposedCourse": null,
      "created_at": "2026-11-23T20:00:00Z",
      "updated_at": "2026-11-23T20:00:00Z"
    }
  ],
  "links": { ... },
  "meta": { ... }
}
```

---

### 6.3 Detalle de inscripción propia (Tutor)
- **Ruta:** `/api/registrations/me/{id}`
- **Método:** `GET`
- **Acceso:** `TUTOR` (dueño del alumno/inscripción)
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found` (inexistente o ajena al tutor)
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK - Detalle acotado, sin DNI/nacimiento/rutas de certificados):**
```json
{
  "data": {
    "id": "uuid",
    "status": "PENDING | APPROVED | REJECTED | OBSERVED | PROPOSED_REASSIGNMENT",
    "student": {
      "id": "uuid",
      "studentCuil": "string",
      "firstName": "string",
      "lastName": "string"
    },
    "course": {
      "id": "uuid",
      "year": 2026,
      "studyYear": 3,
      "division": "1",
      "cycle": "basic",
      "shift": "morning",
      "speciality": "informatics"
    },
    "institutionOfOrigin": "string|null",
    "relationship": "string",
    "photoAuthorization": true,
    "healthProblem": false,
    "inclusionStudent": false,
    "contactImpediment": false,
    "legalProceedings": false,
    "hasHealthProblemCertificate": false,
    "hasInclusionStudentCertificate": false,
    "hasContactImpedimentCertificate": false,
    "hasLegalProceedingsCertificate": false,
    "healthProblemCertificateMessage": "Sin certificado adjunto. | Certificado adjunto.",
    "inclusionStudentCertificateMessage": "Sin certificado adjunto. | Certificado adjunto.",
    "contactImpedimentCertificateMessage": "Sin certificado adjunto. | Certificado adjunto.",
    "legalProceedingsCertificateMessage": "Sin certificado adjunto. | Certificado adjunto."
  },
  "message": "OK",
  "errors": null
}
```
- **Campos adicionales según estado:**
  - `PENDING`: sin campos adicionales de resolución.
  - `OBSERVED`: `observations`, `pendingSubjects`, `missingDocumentation`.
  - `PROPOSED_REASSIGNMENT`: `reassignmentReason`, `proposedCourse` (`id`, `year`, `studyYear`, `division`, `cycle`, `shift`, `speciality`), `observations`, `pendingSubjects`, `missingDocumentation`.
  - `APPROVED`: `observations`, `pendingSubjects`, `missingDocumentation`, `fileNumber`, `book`, `folio`.
  - `REJECTED`: `observations`, `pendingSubjects`, `missingDocumentation`.

---

### 6.4 Última inscripción aprobada de un alumno para autocompletar
- **Ruta:** `/api/registrations/student/{studentId}/latest`
- **Método:** `GET`
- **Acceso:** `TUTOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "studentId": "uuid",
    "idCourse": "uuid",
    "institutionOfOrigin": "string|null",
    "photoAuthorization": true,
    "relationship": "string",
    "healthProblem": false,
    "inclusionStudent": false,
    "contactImpediment": false,
    "legalProceedings": false,
    "course": {
      "id": "uuid",
      "code": "string",
      "year": 2025,
      "studyYear": 1,
      "division": "1ra",
      "cycle": "basic",
      "shift": "morning",
      "speciality": "basic"
    },
    "created_at": "2025-11-20T10:00:00Z",
    "updated_at": "2025-11-20T10:00:00Z"
  }
}
```

---

### 6.5 Editar solicitud propia en PENDING u OBSERVED (Tutor)
- **Ruta:** `/api/registrations/{id}`
- **Método:** `PUT`
- **Acceso:** `TUTOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict` (si el estado no es PENDING ni OBSERVED), `422 Unprocessable Entity`
- **Content-Type:** `application/json` o `multipart/form-data`
- **Campos de Solicitud (`studentId` no se envía, se conserva el alumno original):**
```json
{
  "idCourse": "uuid (obligatorio)",
  "relationship": "string (min:1, max:100, obligatorio)",
  "user_phone": "string (opcional)",
  "institutionOfOrigin": "string|null",
  "photoAuthorization": true,
  "healthProblem": true,
  "inclusionStudent": false,
  "contactImpediment": false,
  "legalProceedings": false,
  "healthProblemCertificate": "archivo binario PDF/JPG/PNG/WEBP <= 5MB (opcional)",
  "inclusionStudentCertificate": "archivo binario (opcional)",
  "contactImpedimentCertificate": "archivo binario (opcional)",
  "legalProceedingsCertificate": "archivo binario (opcional)"
}
```
- **JSON de Respuesta (200 OK - Regresa automáticamente al estado PENDING):**
```json
{
  "data": {
    "id": "uuid",
    "status": "PENDING",
    "studentId": "uuid",
    "idCourse": "uuid",
    "proposedCourseId": null,
    "institutionOfOrigin": "string|null",
    "relationship": "string",
    "photoAuthorization": true,
    "healthProblem": true,
    "inclusionStudent": false,
    "contactImpediment": false,
    "legalProceedings": false,
    "hasHealthProblemCertificate": true,
    "hasInclusionStudentCertificate": false,
    "hasContactImpedimentCertificate": false,
    "hasLegalProceedingsCertificate": false,
    "reassignmentReason": null,
    "observations": null,
    "pendingSubjects": null,
    "missingDocumentation": null,
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:30:00Z"
  }
}
```

---

### 6.6 Responder propuesta de reasignación (Tutor)
- **Ruta:** `/api/registrations/{id}/reply-reassignment`
- **Método:** `PUT`
- **Acceso:** `TUTOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict` (si no está en PROPOSED_REASSIGNMENT), `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "accepted": true
}
```
- **JSON de Respuesta (200 OK - Si accepted: true pasa a APPROVED con cupo en nuevo curso; si false pasa a REJECTED):**
```json
{
  "data": {
    "id": "uuid",
    "status": "APPROVED | REJECTED",
    "studentId": "uuid",
    "idCourse": "uuid (curso final asignado)",
    "proposedCourseId": "uuid|null",
    "reassignmentReason": "string|null",
    "observations": "string|null",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:35:00Z"
  }
}
```

---

### 6.7 Bandeja de solicitudes abiertas para secretaría (`PENDING` u `OBSERVED`)
- **Ruta:** `/api/registrations/open`
- **Método:** `GET`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`
- **Parámetros de consulta (Query params):** `sort` (`recent|oldest`), `page`, `per_page`
- **JSON de Respuesta (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid",
      "status": "PENDING | OBSERVED",
      "studentId": "uuid",
      "idCourse": "uuid",
      "observations": "string|null",
      "student": {
        "id": "uuid",
        "studentCuil": "string",
        "firstName": "string",
        "lastName": "string"
      },
      "course": {
        "id": "uuid",
        "code": "string",
        "year": 2026,
        "studyYear": 1,
        "division": "1ra",
        "cycle": "basic",
        "shift": "morning",
        "speciality": "basic"
      },
      "created_at": "2026-11-23T20:00:00Z",
      "updated_at": "2026-11-23T20:00:00Z"
    }
  ],
  "links": { ... },
  "meta": { ... }
}
```

---

### 6.8 Bandeja de solicitudes pendientes (`PENDING`)
- **Ruta:** `/api/registrations/pending`
- **Método:** `GET`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`
- **Parámetros de consulta (Query params):** `sort` (`recent|oldest`), `page`, `per_page`
- **JSON de Respuesta (200 OK):** Colección paginada de solicitudes con `status: "PENDING"`.

---

### 6.9 Bandeja de solicitudes observadas (`OBSERVED`)
- **Ruta:** `/api/registrations/observed`
- **Método:** `GET`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`
- **Parámetros de consulta (Query params):** `sort` (`recent|oldest`), `page`, `per_page`
- **JSON de Respuesta (200 OK):** Colección paginada de solicitudes con `status: "OBSERVED"` y campo `observations`.

---

### 6.10 Listado general filtrable de inscripciones
- **Ruta:** `/api/registrations`
- **Método:** `GET`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`
- **Parámetros de consulta (Query params):**
  - `year`: integer (opcional)
  - `studyYear`: integer (opcional)
  - `division`: string (opcional)
  - `cycle`: string (opcional)
  - `shift`: string (opcional)
  - `speciality`: string (opcional)
  - `studentDni`: string (opcional)
  - `studentCuil`: string (opcional)
  - `studentLastName`: string (opcional)
  - `studentFirstName`: string (opcional)
  - `status`: `PENDING | APPROVED | REJECTED | OBSERVED | PROPOSED_REASSIGNMENT` (opcional)
  - `sort`: `recent | oldest` (opcional)
  - `page`: integer (min: 1, opcional)
  - `per_page`: integer (min: 1, max: 100, opcional, default: 15)
- **JSON de Respuesta (200 OK):** Colección paginada de RegistrationResource con datos de alumno y curso.

---

### 6.11 Detalle completo de una inscripción por ID (Roles Altos)
- **Ruta:** `/api/registrations/{id}`
- **Método:** `GET`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK - Incluye studentDni, birthdate y capacidad del curso):**
```json
{
  "data": {
    "id": "uuid",
    "status": "PENDING | APPROVED | REJECTED | OBSERVED | PROPOSED_REASSIGNMENT",
    "studentId": "uuid",
    "idCourse": "uuid",
    "proposedCourseId": "uuid|null",
    "institutionOfOrigin": "string|null",
    "relationship": "string",
    "photoAuthorization": true,
    "healthProblem": false,
    "inclusionStudent": false,
    "contactImpediment": false,
    "legalProceedings": false,
    "hasHealthProblemCertificate": false,
    "hasInclusionStudentCertificate": false,
    "hasContactImpedimentCertificate": false,
    "hasLegalProceedingsCertificate": false,
    "reassignmentReason": "string|null",
    "observations": "string|null",
    "pendingSubjects": null,
    "missingDocumentation": null,
    "student": {
      "id": "uuid",
      "studentDni": "string",
      "studentCuil": "string",
      "firstName": "string",
      "lastName": "string",
      "birthdate": "YYYY-MM-DD"
    },
    "course": {
      "id": "uuid",
      "code": "string",
      "year": 2026,
      "studyYear": 1,
      "division": "1ra",
      "cycle": "basic",
      "shift": "morning",
      "speciality": "basic",
      "currentCapacity": 15,
      "maxCapacity": 30
    },
    "proposedCourse": null,
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:00:00Z"
  }
}
```

---

### 6.12 Aprobar solicitud de inscripción
- **Ruta:** `/api/registrations/{id}/approve`
- **Método:** `PUT`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "observations": "string (opcional)",
  "pendingSubjects": ["Lengua", "Matemática"] (opcional),
  "missingDocumentation": "string (opcional)",
  "fileNumber": "string (max:20, opcional/nullable)",
  "book": "string (max:100, opcional/nullable)",
  "folio": "string (max:20, opcional/nullable)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "status": "APPROVED",
    "studentId": "uuid",
    "idCourse": "uuid",
    "observations": "string|null",
    "pendingSubjects": ["Lengua", "Matemática"],
    "missingDocumentation": "string|null",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:40:00Z"
  }
}
```

---

### 6.13 Rechazar solicitud de inscripción
- **Ruta:** `/api/registrations/{id}/reject`
- **Método:** `PUT`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "observations": "string (opcional)",
  "missingDocumentation": "string (opcional)",
  "fileNumber": "string (max:20, opcional/nullable)",
  "book": "string (max:100, opcional/nullable)",
  "folio": "string (max:20, opcional/nullable)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "status": "REJECTED",
    "studentId": "uuid",
    "idCourse": "uuid",
    "observations": "string|null",
    "missingDocumentation": "string|null",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:41:00Z"
  }
}
```

---

### 6.14 Observar solicitud de inscripción (`OBSERVED`)
- **Ruta:** `/api/registrations/{id}/observe`
- **Método:** `PUT`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict` (si no está en PENDING), `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "observations": "string (min:1, obligatorio: detalla qué falta o está mal)",
  "fileNumber": "string (max:20, opcional/nullable)",
  "book": "string (max:100, opcional/nullable)",
  "folio": "string (max:20, opcional/nullable)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "status": "OBSERVED",
    "studentId": "uuid",
    "idCourse": "uuid",
    "observations": "Falta adjuntar certificado de salud.",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:42:00Z"
  }
}
```

---

### 6.15 Proponer reasignación de curso
- **Ruta:** `/api/registrations/{id}/propose-reassignment`
- **Método:** `PUT`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict`, `422 Unprocessable Entity`
- **JSON de Solicitud:**
```json
{
  "newCourseId": "uuid (obligatorio)",
  "reassignmentReason": "string (min:1, obligatorio)",
  "observations": "string (opcional)",
  "fileNumber": "string (max:20, opcional/nullable)",
  "book": "string (max:100, opcional/nullable)",
  "folio": "string (max:20, opcional/nullable)"
}
```
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "status": "PROPOSED_REASSIGNMENT",
    "studentId": "uuid",
    "idCourse": "uuid (curso original)",
    "proposedCourseId": "uuid (curso propuesto alternativo)",
    "reassignmentReason": "Sin vacantes en turno mañana.",
    "observations": "string|null",
    "created_at": "2026-11-23T20:00:00Z",
    "updated_at": "2026-11-23T20:43:00Z"
  }
}
```

---

## 7. Notificaciones (`/api/notifications`)

### 7.1 Enviar una notificación
- **Ruta:** `/api/notifications`
- **Método:** `POST`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `201 Created`, `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`
- **Content-Type:** `application/json` (sin adjunto) o `multipart/form-data` (con adjunto)
- **Campos de Solicitud:**
```json
{
  "title": "string (1 a 80 caracteres, obligatorio)",
  "content": "string (obligatorio)",
  "audience": "individual | course | allTutors (obligatorio)",
  "recipientId": "uuid (obligatorio si audience=individual; prohibido en otras)",
  "courseId": "uuid (obligatorio si audience=course; prohibido en otras)",
  "attachment": "archivo binario PDF/JPG/PNG/WEBP <= 5MB (opcional)"
}
```
- **JSON de Respuesta (201 Created):**
```json
{
  "data": {
    "id": "uuid"
  },
  "message": "Notificación enviada correctamente.",
  "errors": []
}
```

---

### 7.2 Bandeja de notificaciones del usuario autenticado
- **Ruta:** `/api/notifications`
- **Método:** `GET`
- **Acceso:** Destinatario verificado
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid",
      "title": "string",
      "content": "string",
      "isRead": false,
      "readAt": null,
      "hasAttachment": true,
      "attachmentUrl": "http://localhost:8000/api/notifications/{notificationId}/attachment",
      "sentAt": "2026-11-23T18:00:00Z"
    }
  ]
}
```

---

### 7.3 Marcar notificación propia como leída
- **Ruta:** `/api/notifications/{notificationId}/read`
- **Método:** `PATCH`
- **Acceso:** Destinatario de la notificación
- **Códigos HTTP:** `200 OK`, `401 Unauthorized`, `404 Not Found`
- **Solicitud:** Sin cuerpo.
- **JSON de Respuesta (200 OK):**
```json
{
  "data": {
    "id": "uuid",
    "title": "string",
    "content": "string",
    "isRead": true,
    "readAt": "2026-11-23T20:50:00Z",
    "hasAttachment": false,
    "sentAt": "2026-11-23T18:00:00Z"
  }
}
```

---

### 7.4 Descargar archivo adjunto de una notificación
- **Ruta:** `/api/notifications/{notificationId}/attachment`
- **Método:** `GET`
- **Acceso:** Destinatario de la notificación
- **Códigos HTTP:** `200 OK` (Streamed binary), `401 Unauthorized`, `404 Not Found`
- **Solicitud:** Sin cuerpo.
- **Cabeceras de Respuesta:** `Content-Type: application/pdf` (o imagen), `Content-Disposition: attachment; filename="..."`

---

## 8. Reportes Descargables (`/api/reports`, `/api/registrations/{id}/form`)

> **Nota:** Todos los informes descargables se sintetizan al momento de la petición en memoria RAM (sin persistencia en disco ni BD).

### 8.1 Descargar Formulario Oficial de Inscripción en PDF
- **Ruta:** `/api/registrations/{id}/form`
- **Método:** `GET`
- **Acceso:** `TUTOR` dueño de la inscripción, `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK` (Binary PDF), `401 Unauthorized`, `403 Forbidden` (si la inscripción no está en APPROVED), `404 Not Found` (inexistente o ajena), `422 Unprocessable Entity` (si el curso vinculado no está disponible)
- **Solicitud:** Sin cuerpo.
- **Cabeceras de Respuesta:**
  - `Content-Type: application/pdf`
  - `Content-Disposition: attachment; filename="inscripcion-{uuid}.pdf"`

---

### 8.2 Descargar Listado de Alumnos Inscriptos en XLSX
- **Ruta:** `/api/reports/enrolled-students`
- **Método:** `GET`
- **Acceso:** `ADMINISTRATIVO`, `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK` (Binary XLSX), `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity`
- **Parámetros de consulta (Query params opcionales y combinables):**
  - `year`: integer de 4 dígitos con cursos registrados
  - `studyYear`: `1 | 2 | 3 | 4 | 5 | 6`
  - `shift`: `morning | afternoon | night`
  - `speciality`: `basic | informatics | electronics`
- **Cabeceras de Respuesta:**
  - `Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`
  - `Content-Disposition: attachment; filename="listado-alumnos.xlsx"` (o `listado-alumnos-{filtros}.xlsx`)

---

### 8.3 Descargar Padrón de Personal de Rol Alto en PDF
- **Ruta:** `/api/reports/staff`
- **Método:** `GET`
- **Acceso:** `ADMINISTRADOR`
- **Códigos HTTP:** `200 OK` (Binary PDF), `401 Unauthorized`, `403 Forbidden`
- **Solicitud:** Sin cuerpo.
- **Cabeceras de Respuesta:**
  - `Content-Type: application/pdf`
  - `Content-Disposition: attachment; filename="listado-staff.pdf"`
