# Panel de Administración EduAvi

Este panel de administración permite gestionar usuarios y solicitudes de cambio de rol de la aplicación móvil EduAvi.

## Funcionalidades

### 🏠 Dashboard
- Resumen estadístico de usuarios y solicitudes
- Acceso rápido a las diferentes secciones
- Métricas en tiempo real

### 👥 Gestión de Usuarios
- Lista completa de usuarios registrados
- Filtrado por rol (Estudiante, Profesional, Administrador)
- Búsqueda por nombre o email
- Cambio directo de rol de usuario
- Visualización de detalles de usuario

### 📝 Solicitudes de Cambio de Rol
- Revisión de solicitudes pendientes
- Aprobación o rechazo de solicitudes
- Filtrado por estado (Pendiente, Aprobada, Rechazada)
- Historial completo de solicitudes

## Cómo usar

### Ejecutar el Panel de Administración

Para ejecutar el panel de administración en web:

```bash
# Desde la raíz del proyecto
flutter run -t lib/main_admin.dart -d chrome --web-port 8080
```

### Acceso

1. Abrir el navegador en `http://localhost:8080`
2. Iniciar sesión con credenciales de administrador
3. Solo usuarios con rol 'admin' pueden acceder al panel

### Estructura del Proyecto

```
lib/
├── main_admin.dart                 # Punto de entrada para admin
├── core/
│   ├── models/
│   │   ├── admin_app_user.dart     # Modelo de usuario para admin
│   │   └── admin_role_request.dart # Modelo de solicitud de rol
│   ├── providers/
│   │   ├── admin_auth_provider.dart # Autenticación admin
│   │   └── admin_user_provider.dart # Gestión de usuarios
│   ├── router/
│   │   └── admin_router.dart       # Rutas del panel admin
│   └── theme/
│       └── admin_theme.dart        # Tema visual del admin
└── admin_features/
    ├── auth/
    │   └── admin_login_screen.dart       # Pantalla de login
    ├── dashboard/
    │   └── admin_dashboard_screen.dart   # Dashboard principal
    ├── layout/
    │   └── admin_layout_screen.dart      # Layout base
    ├── role_requests/
    │   └── admin_role_requests_screen.dart # Gestión de solicitudes
    └── users/
        └── admin_users_screen.dart       # Gestión de usuarios
```

## Configuración de Firebase

### Colecciones Requeridas

#### `users`
```json
{
  "id": "user_id",
  "email": "user@example.com",
  "displayName": "Usuario Ejemplo",
  "role": "student|professional|admin",
  "isActive": true,
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp"
}
```

#### `role_requests`
```json
{
  "id": "request_id",
  "userId": "user_id",
  "userEmail": "user@example.com",
  "requestedRole": "professional",
  "reason": "Razón de la solicitud",
  "status": "pending|approved|rejected",
  "createdAt": "Timestamp",
  "reviewedAt": "Timestamp",
  "rejectionReason": "Razón del rechazo (opcional)"
}
```

### Reglas de Seguridad de Firestore

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Usuarios: solo administradores pueden leer/escribir
    match /users/{userId} {
      allow read, write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Solicitudes de rol: usuarios pueden crear, admins pueden leer/escribir
    match /role_requests/{requestId} {
      allow read, write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
      allow create: if request.auth != null && request.auth.uid == resource.data.userId;
    }
  }
}
```

## Seguridad

- ✅ Autenticación requerida para acceso
- ✅ Verificación de rol de administrador
- ✅ Rutas protegidas
- ✅ Reglas de seguridad de Firestore
- ✅ Validación en el frontend y backend

## Flujo de Trabajo

### Solicitud de Cambio de Rol
1. Usuario móvil solicita cambio a profesional
2. Se crea documento en `role_requests` con estado "pending"
3. Administrador revisa en el panel web
4. Administrador aprueba o rechaza la solicitud
5. Si se aprueba, se actualiza el rol del usuario automáticamente
6. Estado de la solicitud se actualiza a "approved" o "rejected"

### Gestión de Usuarios
1. Administrador accede a la sección de usuarios
2. Puede filtrar y buscar usuarios específicos
3. Ver detalles completos de cada usuario
4. Cambiar rol directamente si es necesario
5. Los cambios se reflejan inmediatamente en Firebase

## Tecnologías Utilizadas

- **Flutter Web**: Frontend del panel de administración
- **Firebase Auth**: Autenticación de usuarios
- **Cloud Firestore**: Base de datos en tiempo real
- **Provider**: Gestión de estado
- **Go Router**: Navegación y rutas
- **Material 3**: Sistema de diseño

## Próximas Mejoras

- [ ] Exportación de datos de usuarios
- [ ] Métricas avanzadas y gráficos
- [ ] Sistema de notificaciones
- [ ] Logs de actividad de administrador
- [ ] Gestión de permisos granulares
- [ ] Backup y restauración de datos