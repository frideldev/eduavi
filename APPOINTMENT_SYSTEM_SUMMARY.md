# Sistema de Citas - Resumen de Implementación

## 📋 Descripción General

Se ha implementado un sistema completo de reserva de citas con confirmación de pago vía QR o WhatsApp.

## 🗄️ Estructura de Firestore

### Colección: `appointments`

Cada documento de cita contiene los siguientes campos:

```javascript
{
  // IDs de referencia
  professionalId: String,      // UID del especialista
  parentId: String,             // UID del padre/usuario
  childId: String,              // UID del niño (temporalmente igual al parentId)
  
  // Información del cliente
  childName: String,
  parentName: String,
  parentPhone: String,
  parentEmail: String,
  
  // Información de la cita
  scheduledDate: Timestamp,     // Fecha de la cita
  startTime: Timestamp,         // Hora de inicio
  endTime: Timestamp,           // Hora de fin
  type: String,                 // "consultation", "evaluation", "therapy", etc.
  status: String,               // "pending", "confirmed", "completed", "cancelled"
  notes: String,                // Notas adicionales
  location: String,             // Ubicación física o "En línea"
  isVirtual: Boolean,           // true para citas virtuales
  
  // Información de pago
  fee: Number,                  // Monto a pagar
  paymentStatus: String,        // "pending", "paid", "partiallyPaid", etc.
  paidAmount: Number,           // Monto pagado
  
  // Timestamps
  createdAt: Timestamp,         // Fecha de creación
  completedAt: Timestamp,       // Fecha de completado (nullable)
  confirmedAt: Timestamp,       // Fecha de confirmación (nullable)
  cancelledAt: Timestamp,       // Fecha de cancelación (nullable)
  
  // Metadata
  metadata: {
    paymentMethod: String,      // "qr" o "whatsapp"
    bookingSource: String,      // "mobile_app"
    modality: String,           // "Virtual" o "Presencial"
  }
}
```

## 🎨 Componentes Implementados

### 1. **BookingPaymentScreen**
Ubicación: `lib/features/appointments/booking_payment_screen.dart`

Pantalla principal de confirmación de pago con:

#### Características:
- **Resumen de la cita**: Muestra especialista, fecha/hora, modalidad y precio
- **Selector de método de pago**: Tab entre QR y WhatsApp
- **Vista QR**:
  - Código QR generado con información de pago
  - Datos bancarios mostrados
  - Confirmación manual de pago realizado
- **Vista WhatsApp**:
  - Redirección automática a WhatsApp
  - Mensaje predefinido con información de la cita
  - Confirmación directa con el especialista

#### Flujo:
1. Usuario selecciona horario en `QuickBookingScreen`
2. Click en "Continuar con Reserva"
3. Navega a `BookingPaymentScreen`
4. Selecciona método de pago:
   - **QR Directo**: Ve código QR de cuenta EDUAVI, realiza pago, confirma
   - **Atención al Cliente**: Se abre WhatsApp con operador EDUAVI
5. **Si QR**: Ve código QR, realiza pago, confirma manualmente
6. **Si WhatsApp**: 
   - Se abre WhatsApp del operador de EDUAVI (no del especialista)
   - Recibe código de reserva único (EDU + timestamp)
   - Coordina pago: Efectivo, Transferencia o QR
   - Operador guía en el proceso completo
7. Cita se crea en Firestore con estado "pending"
8. Diálogo de éxito con resumen completo
9. Navegación de vuelta a pantalla principal

### 2. **QuickBookingScreen** (Actualizado)
Ubicación: `lib/features/appointments/quick_booking_screen.dart`

#### Cambios realizados:
- Agregado import de `BookingPaymentScreen`
- Botón "Continuar con Reserva" navega a la pantalla de pago
- Pasa los parámetros necesarios:
  - `professional`: Perfil del especialista
  - `selectedTime`: Hora seleccionada
  - `modality`: "Virtual" o "Presencial"
  - `price`: 50 BOB (Virtual) o 70 BOB (Presencial)

## 💳 Métodos de Pago

### Opción 1: Código QR
```dart
enum PaymentMethod {
  qr,
  whatsapp,
}
```

**Datos QR incluidos:**
- Nombre del especialista
- Monto a pagar
- Fecha y hora de la cita
- Modalidad
- Datos bancarios (cuenta, banco, titular)
- Referencia única de transacción

### Opción 2: WhatsApp
**Mensaje predefinido enviado:**
```
¡Hola! Deseo realizar el pago de mi cita en EDUAVI 🏥

📋 *Código de Reserva*
EDU[código único]

📅 *Detalles de la Cita*
Especialista: [Nombre]
Especialidad: [Especialidad]
Fecha/Hora: [Fecha/Hora]
Modalidad: [Virtual/Presencial]

💰 *Información de Pago*
Monto Total: [Precio] BOB

👤 *Mis Datos*
Nombre: [Nombre del usuario]
Teléfono: [Si disponible]

¿Cómo puedo realizar el pago? (Efectivo/Transferencia/QR)
```

**Número de WhatsApp:** Operador de Atención al Cliente EDUAVI (centralizado)
- No contacta directamente al especialista
- Todas las transacciones pasan por el equipo de EDUAVI
- Mayor control y seguridad en los pagos
- Opciones flexibles: Efectivo, Transferencia, QR

**Opciones de Pago Coordinadas:**
- 💳 **Transferencia Bancaria**: Cliente coordina con operador
- 📱 **Código QR Bancario**: Operador envía QR específico
- 💵 **Pago en Efectivo**: Cliente acude a oficina EDUAVI

## 🔄 Estados de las Citas

### AppointmentStatus
- `pending`: Cita creada, esperando confirmación
- `confirmed`: Especialista confirmó el pago
- `inProgress`: Cita en curso
- `completed`: Cita finalizada
- `cancelled`: Cita cancelada
- `noShow`: Cliente no asistió
- `rescheduled`: Cita reagendada

### PaymentStatus
- `pending`: Pago pendiente
- `paid`: Pago completo
- `partiallyPaid`: Pago parcial
- `overdue`: Pago vencido
- `refunded`: Pago reembolsado

## 📦 Dependencias Agregadas

```yaml
# pubspec.yaml
dependencies:
  url_launcher: ^6.2.2    # Para abrir WhatsApp
  qr_flutter: ^4.1.0      # Para generar códigos QR
```

## 🚀 Próximos Pasos Sugeridos

### Para el Especialista:
1. **Vista de citas pendientes**: Lista de citas por confirmar
2. **Confirmación de pago**: Acción para marcar pago como recibido
3. **Panel de citas del día**: Vista rápida de citas programadas
4. **Historial de citas**: Citas pasadas con estado

### Para el Usuario:
1. **Mis citas**: Lista de citas reservadas con estado
2. **Cancelación de citas**: Opción para cancelar con razón
3. **Recordatorios**: Notificaciones antes de la cita
4. **Historial de pagos**: Resumen de pagos realizados

### Mejoras Técnicas:
1. **QR bancario real**: Integrar con QR de bancos bolivianos (BNB, etc.)
2. **Verificación automática de pago**: Webhook o API bancaria
3. **Notificaciones push**: Firebase Cloud Messaging para confirmaciones
4. **Sistema de recordatorios**: Notificaciones 24h y 1h antes
5. **Calendario integrado**: Vista de disponibilidad en tiempo real
6. **Videollamada integrada**: Para citas virtuales

## 📝 Notas Importantes

### Configuración de WhatsApp:
- El número de WhatsApp es del **operador de atención al cliente de EDUAVI**
- **NO es el número del especialista individual**
- Centralización de pagos para mayor control y seguridad
- Formato esperado: 59170000000 (sin el +)
- Variable: `customerServiceWhatsApp` en BookingPaymentScreen
- Se debe configurar con el número real del operador de EDUAVI

### Código de Referencia:
- Formato: `EDU` + últimos 6 dígitos del timestamp
- Ejemplo: `EDU847392`
- Único para cada reserva
- Facilita rastreo y soporte al cliente
- Se incluye en el mensaje de WhatsApp

### Datos QR:
- Actualmente usa datos simulados (cuenta: 1234567890)
- Se debe configurar con los datos reales de la cuenta de EDUAVI
- Considerar implementar QR dinámico con API bancaria

### Seguridad:
- Las citas se crean con estado "pending"
- Requieren confirmación del operador de EDUAVI
- Metadata guarda el método de pago utilizado
- Timestamps automáticos para auditoría
- Código de referencia único para cada reserva
- Pagos centralizados evitan contacto directo especialista-cliente
- Mayor control sobre transacciones

## 🎯 Ejemplo de Uso

```dart
// Navegación desde QuickBookingScreen
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => BookingPaymentScreen(
      professional: professionalProfile,
      selectedTime: "Hoy - 09:00",
      modality: "Virtual",
      price: 50.0,
    ),
  ),
);
```

## ✅ Checklist de Implementación

- [x] Modelo de datos `Appointment` actualizado
- [x] Servicio `AppointmentService` con métodos CRUD
- [x] Pantalla `BookingPaymentScreen` con UI/UX completo
- [x] Integración QR con `qr_flutter`
- [x] Integración WhatsApp con `url_launcher`
- [x] Navegación desde `QuickBookingScreen`
- [x] Creación de citas en Firestore
- [x] Diálogos de confirmación y error
- [x] Validación de datos de usuario
- [ ] Vista de citas para especialista (pendiente)
- [ ] Vista de mis citas para usuario (pendiente)
- [ ] Sistema de notificaciones (pendiente)

## 📊 Consultas Firestore Útiles

### Obtener citas pendientes del especialista:
```dart
FirebaseFirestore.instance
  .collection('appointments')
  .where('professionalId', isEqualTo: userId)
  .where('status', isEqualTo: 'pending')
  .orderBy('scheduledDate')
  .snapshots()
```

### Obtener citas del día:
```dart
final today = DateTime.now();
final startOfDay = DateTime(today.year, today.month, today.day);
final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

FirebaseFirestore.instance
  .collection('appointments')
  .where('professionalId', isEqualTo: userId)
  .where('scheduledDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
  .where('scheduledDate', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
  .snapshots()
```

---

**Autor:** GitHub Copilot  
**Fecha:** 2024  
**Versión:** 1.0
