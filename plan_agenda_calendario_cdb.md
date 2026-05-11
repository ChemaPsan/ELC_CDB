# Plan de Nueva Funcionalidad – Agenda / Calendario en App CDB

## 1. Contexto

Actualmente la app CDB cuenta con secciones principales para la gestión de información financiera personal, como gastos e ingresos.

Se requiere agregar una nueva funcionalidad dentro de la app, al mismo nivel visual y funcional que las secciones actuales de **Gastos** e **Ingresos**.

La nueva sección será una **Agenda / Calendario**, desde donde el usuario podrá visualizar fechas, registrar eventos, consultar actividades del día y crear registros financieros relacionados con una fecha específica.

---

## 2. Objetivo

Agregar una nueva sección llamada:

```text
Agenda / Calendario
```

Esta sección permitirá al usuario:

- Visualizar un calendario.
- Cambiar la vista por día, mes y año.
- Registrar eventos.
- Recibir notificaciones de eventos.
- Registrar gastos desde un día seleccionado.
- Registrar ingresos desde un día seleccionado.
- Registrar cuentas por cobrar con fecha de cobro basada en el día seleccionado.
- Agregar notas simples.
- Agregar checklists.

---

## 3. Ubicación dentro de la app

La sección de **Agenda / Calendario** deberá agregarse al mismo nivel donde actualmente se muestran las secciones principales de:

- Gastos
- Ingresos

Ejemplo conceptual:

```text
Gastos | Ingresos | Agenda
```

O en la estructura visual equivalente que tenga actualmente la app.

---

## 4. Nombre sugerido de la sección

Nombre recomendado:

```text
Agenda
```

Nombre alternativo:

```text
Calendario
```

Recomendación final:

```text
Agenda
```

Motivo: “Agenda” comunica mejor que no solo se trata de visualizar fechas, sino también de registrar eventos, notas, checklist y actividades financieras relacionadas con un día.

---

## 5. Funcionalidades principales

## 5.1. Visualización de calendario

La nueva sección deberá permitir visualizar un calendario con al menos tres modos:

```text
Vista por día
Vista por mes
Vista por año
```

### Vista por día

Debe mostrar la información del día seleccionado:

- Fecha seleccionada.
- Eventos registrados para ese día.
- Notas del día.
- Checklist del día.
- Accesos rápidos para registrar:
  - Gasto
  - Ingreso
  - Cuenta por cobrar

---

### Vista por mes

Debe mostrar el calendario mensual.

Cada día podrá mostrar indicadores visuales cuando tenga información asociada, por ejemplo:

- Evento registrado.
- Nota registrada.
- Checklist registrado.
- Gasto registrado.
- Ingreso registrado.
- Cuenta por cobrar programada.

No es necesario mostrar todo el detalle en la vista mensual; basta con indicar que ese día contiene información.

---

### Vista por año

Debe permitir al usuario navegar entre meses del año.

La vista anual deberá servir principalmente para navegación rápida.

---

## 6. Selección de día

Cuando el usuario seleccione un día específico dentro del calendario, la app deberá abrir o mostrar la vista de detalle de ese día.

La fecha seleccionada se utilizará como contexto para las acciones rápidas disponibles.

Ejemplo:

```text
Usuario selecciona: 15 de mayo de 2026
```

Todas las acciones rápidas deberán usar esa fecha como fecha base.

---

## 7. Registro de eventos

## 7.1. Alta de evento

Desde la Agenda, el usuario deberá poder registrar eventos asociados a una fecha.

Campos sugeridos para evento:

| Campo | Descripción | Obligatorio |
|---|---|---|
| Título | Nombre del evento | Sí |
| Descripción | Detalle opcional del evento | No |
| Fecha del evento | Fecha seleccionada en el calendario | Sí |
| Hora del evento | Hora opcional del evento | No |
| Notificación | Activar recordatorio | Sí, por defecto activo |

---

## 7.2. Fecha del evento

Cuando el usuario registre un evento desde un día seleccionado, la fecha del evento deberá tomar automáticamente la fecha seleccionada en el calendario.

Ejemplo:

```text
Día seleccionado: 20 de mayo de 2026
Evento registrado: Pago de colegiatura
Fecha del evento: 20 de mayo de 2026
```

---

## 7.3. Notificaciones de calendario

Los eventos registrados en la Agenda deberán integrarse con el sistema de notificaciones de la app.

Regla principal:

```text
Toda notificación de evento de calendario deberá programarse a las 9:00 AM del día del evento.
```

Ejemplo:

```text
Evento: Pago de tarjeta
Fecha del evento: 10 de junio de 2026
Notificación programada: 10 de junio de 2026, 09:00 AM
```

---

## 7.4. Comportamiento de la notificación

La notificación deberá mostrar información clara del evento.

Texto sugerido:

```text
Tienes un evento hoy: [Título del evento]
```

Ejemplo:

```text
Tienes un evento hoy: Pago de tarjeta
```

---

## 8. Accesos rápidos desde un día seleccionado

Al seleccionar un día específico en la Agenda, la vista de detalle del día deberá mostrar botones de acceso rápido.

Botones requeridos:

```text
Registrar gasto
Registrar ingreso
Registrar cuenta por cobrar
Agregar nota
Agregar checklist
```

---

## 9. Registrar gasto desde Agenda

## 9.1. Regla funcional

Al seleccionar un día en el calendario, el usuario podrá tocar el botón:

```text
Registrar gasto
```

Este botón deberá abrir la misma función o pantalla que actualmente se utiliza desde el botón principal de registro de gastos.

La única diferencia será que la fecha del gasto deberá tomar automáticamente la fecha seleccionada en el calendario.

---

## 9.2. Reutilización de lógica existente

No se debe crear una lógica nueva de registro de gasto si ya existe una función principal para registrar gastos.

Se debe reutilizar la función actual y enviarle como parámetro la fecha seleccionada.

Ejemplo conceptual:

```text
abrirRegistroGasto(fechaSeleccionada)
```

---

## 9.3. Ejemplo de comportamiento

```text
Usuario selecciona: 08 de mayo de 2026
Usuario toca: Registrar gasto
La app abre la pantalla actual de registro de gasto
La fecha del gasto aparece precargada como: 08 de mayo de 2026
```

El usuario podrá modificar los demás campos normalmente.

---

## 10. Registrar ingreso desde Agenda

## 10.1. Regla funcional

Al seleccionar un día en el calendario, el usuario podrá tocar el botón:

```text
Registrar ingreso
```

Este botón deberá abrir la misma función o pantalla que actualmente se utiliza desde el botón principal de registro de ingresos.

La única diferencia será que la fecha del ingreso deberá tomar automáticamente la fecha seleccionada en el calendario.

---

## 10.2. Reutilización de lógica existente

No se debe crear una lógica nueva de registro de ingreso si ya existe una función principal para registrar ingresos.

Se debe reutilizar la función actual y enviarle como parámetro la fecha seleccionada.

Ejemplo conceptual:

```text
abrirRegistroIngreso(fechaSeleccionada)
```

---

## 10.3. Ejemplo de comportamiento

```text
Usuario selecciona: 08 de mayo de 2026
Usuario toca: Registrar ingreso
La app abre la pantalla actual de registro de ingreso
La fecha del ingreso aparece precargada como: 08 de mayo de 2026
```

---

## 11. Registrar cuenta por cobrar desde Agenda

## 11.1. Regla funcional

Al seleccionar un día en el calendario, el usuario podrá tocar el botón:

```text
Registrar cuenta por cobrar
```

Este botón deberá abrir la función o pantalla de registro de cuentas por cobrar.

La fecha de cobro deberá tomar automáticamente la fecha seleccionada en el calendario.

---

## 11.2. Fecha de cobro

La fecha seleccionada en el calendario deberá utilizarse como:

```text
Fecha de cobro
```

Ejemplo:

```text
Usuario selecciona: 30 de mayo de 2026
Usuario toca: Registrar cuenta por cobrar
Fecha de cobro precargada: 30 de mayo de 2026
```

---

## 11.3. Reutilización de lógica existente

Si la app ya cuenta con una función para registrar cuentas por cobrar, se debe reutilizar esa función.

Ejemplo conceptual:

```text
abrirRegistroCuentaPorCobrar(fechaCobroSeleccionada)
```

---

## 12. Notas

## 12.1. Objetivo

Agregar un botón de notas dentro del detalle del día seleccionado.

Botón:

```text
Agregar nota
```

La nota debe permitir al usuario escribir información libre asociada a ese día.

---

## 12.2. Campos sugeridos para nota

| Campo | Descripción | Obligatorio |
|---|---|---|
| Contenido | Texto libre de la nota | Sí |
| Fecha asociada | Día seleccionado en calendario | Sí |
| Fecha de creación | Fecha y hora en que se creó la nota | Sí |

---

## 12.3. Comportamiento esperado

El usuario podrá:

- Crear una nota.
- Consultar notas del día.
- Editar una nota.
- Eliminar una nota.

---

## 13. Checklist

## 13.1. Objetivo

Agregar la posibilidad de crear checklist dentro del detalle de un día seleccionado.

Botón:

```text
Agregar checklist
```

El checklist debe permitir registrar tareas simples.

---

## 13.2. Campos sugeridos para checklist

| Campo | Descripción | Obligatorio |
|---|---|---|
| Título | Nombre del checklist | No |
| Fecha asociada | Día seleccionado en calendario | Sí |
| Elementos | Lista de tareas | Sí |

Cada elemento del checklist deberá tener:

| Campo | Descripción |
|---|---|
| Texto | Descripción de la tarea |
| Completado | Indica si la tarea ya fue marcada como realizada |

---

## 13.3. Comportamiento esperado

El usuario podrá:

- Crear checklist.
- Agregar elementos.
- Marcar elementos como completados.
- Desmarcar elementos.
- Editar elementos.
- Eliminar elementos.
- Eliminar checklist completo.

---

## 14. Vista de detalle del día

Cuando el usuario seleccione un día, se recomienda mostrar una pantalla o sección con esta estructura:

```text
[Fecha seleccionada]

Eventos
- Evento 1
- Evento 2

Notas
- Nota 1
- Nota 2

Checklist
- Tarea 1
- Tarea 2

Acciones rápidas
[Registrar gasto]
[Registrar ingreso]
[Registrar cuenta por cobrar]
[Agregar nota]
[Agregar checklist]
```

---

## 15. Indicadores visuales en calendario

En la vista mensual, cada día puede mostrar pequeños indicadores para señalar que tiene información registrada.

Indicadores sugeridos:

| Tipo de información | Indicador sugerido |
|---|---|
| Evento | Punto o ícono de calendario |
| Gasto | Punto o ícono de salida |
| Ingreso | Punto o ícono de entrada |
| Cuenta por cobrar | Punto o ícono de cobro |
| Nota | Punto o ícono de nota |
| Checklist | Punto o ícono de lista |

Para una primera versión, puede usarse un solo indicador genérico por día con información.

Ejemplo:

```text
Si el día tiene cualquier información asociada, mostrar un punto debajo del número del día.
```

---

## 16. Datos que debe guardar la app

## 16.1. Evento

Estructura conceptual:

```json
{
  "id": "event_001",
  "title": "Pago de tarjeta",
  "description": "Recordar pagar antes del corte",
  "eventDate": "2026-06-10",
  "eventTime": null,
  "notificationEnabled": true,
  "notificationDateTime": "2026-06-10T09:00:00",
  "createdAt": "2026-05-10T12:00:00",
  "updatedAt": "2026-05-10T12:00:00"
}
```

---

## 16.2. Nota

Estructura conceptual:

```json
{
  "id": "note_001",
  "content": "Comprar material para el pedido",
  "noteDate": "2026-06-10",
  "createdAt": "2026-05-10T12:00:00",
  "updatedAt": "2026-05-10T12:00:00"
}
```

---

## 16.3. Checklist

Estructura conceptual:

```json
{
  "id": "checklist_001",
  "title": "Pendientes del día",
  "checklistDate": "2026-06-10",
  "items": [
    {
      "id": "item_001",
      "text": "Revisar pagos pendientes",
      "isCompleted": false
    }
  ],
  "createdAt": "2026-05-10T12:00:00",
  "updatedAt": "2026-05-10T12:00:00"
}
```

---

## 17. Relación con gastos, ingresos y cuentas por cobrar

La Agenda no debe duplicar la lógica de gastos, ingresos ni cuentas por cobrar.

Debe funcionar como una vista de acceso contextual.

Es decir:

```text
Agenda selecciona fecha
↓
Usuario elige acción rápida
↓
Se abre flujo existente
↓
La fecha se precarga con la fecha seleccionada
```

---

## 18. Reglas funcionales

## 18.1. Fecha seleccionada

La fecha seleccionada en la Agenda deberá enviarse como parámetro a las pantallas de registro correspondientes.

Aplica para:

- Gasto
- Ingreso
- Cuenta por cobrar
- Evento
- Nota
- Checklist

---

## 18.2. Notificación fija a las 9:00 AM

Todas las notificaciones de eventos de calendario deben programarse a las:

```text
09:00 AM
```

del día del evento.

---

## 18.3. Eventos sin hora específica

Aunque el usuario capture una hora opcional del evento, la notificación del calendario deberá mantenerse a las 9:00 AM del día del evento, salvo que en una futura versión se defina lo contrario.

---

## 18.4. Datos locales

Toda la información de Agenda deberá guardarse localmente en el dispositivo, igual que el resto de la app.

No se debe utilizar backend, login ni servicios externos.

---

## 18.5. Respaldo

La información de Agenda deberá incluirse en el respaldo local de CDB.

Esto incluye:

- Eventos
- Notas
- Checklists

---

## 19. Requerimientos técnicos

## 19.1. Base de datos local

Agregar nuevas entidades o tablas locales para:

```text
calendar_events
calendar_notes
calendar_checklists
calendar_checklist_items
```

---

## 19.2. Notificaciones locales

Utilizar el mismo mecanismo de notificaciones locales que ya maneje la app.

Si todavía no existe una capa centralizada de notificaciones, se recomienda crear una utilidad o servicio interno para programar notificaciones.

Ejemplo conceptual:

```text
NotificationService.scheduleCalendarEventNotification(
  eventId,
  title,
  eventDate at 09:00 AM
)
```

---

## 19.3. Permisos

La app deberá solicitar permisos de notificación cuando corresponda, de acuerdo con el sistema operativo.

El permiso debe solicitarse de forma clara y contextual, preferentemente cuando el usuario active o cree su primer evento con notificación.

---

## 19.4. Reprogramación de notificaciones

Cuando un evento sea editado, la app deberá:

1. Cancelar la notificación anterior.
2. Programar la nueva notificación a las 9:00 AM de la nueva fecha del evento.

Cuando un evento sea eliminado, la app deberá cancelar la notificación asociada.

---

## 20. Alcance de la primera versión

## 20.1. Dentro del alcance

- Nueva sección Agenda.
- Vista de calendario.
- Navegación por día, mes y año.
- Selección de día.
- Vista de detalle del día.
- Registro de eventos.
- Notificación de eventos a las 9:00 AM.
- Acceso rápido a registrar gasto con fecha seleccionada.
- Acceso rápido a registrar ingreso con fecha seleccionada.
- Acceso rápido a registrar cuenta por cobrar con fecha de cobro seleccionada.
- Registro de notas.
- Registro de checklist.
- Guardado local.
- Inclusión de Agenda en respaldo local.

---

## 20.2. Fuera del alcance

- Sincronización con Google Calendar.
- Sincronización con Apple Calendar.
- Sincronización en la nube.
- Backend.
- Login.
- Invitados a eventos.
- Eventos compartidos.
- Eventos recurrentes.
- Recordatorios con horarios personalizados.
- Vistas avanzadas de productividad.
- Integración con correo.
- Integración con WhatsApp.
- Inteligencia artificial para sugerir eventos.

---

## 21. Solución mínima viable

Para una primera versión, se recomienda implementar:

1. Agregar sección Agenda.
2. Mostrar calendario mensual.
3. Permitir seleccionar un día.
4. Mostrar detalle del día.
5. Registrar eventos básicos.
6. Programar notificación a las 9:00 AM del día del evento.
7. Agregar botón de registrar gasto con fecha seleccionada.
8. Agregar botón de registrar ingreso con fecha seleccionada.
9. Agregar botón de registrar cuenta por cobrar con fecha seleccionada como fecha de cobro.
10. Agregar notas simples.
11. Agregar checklist simple.

La vista por año puede quedar como una mejora posterior si el desarrollo inicial se complica, pero debe considerarse en el diseño para no limitar la arquitectura.

---

## 22. Criterios de aceptación

## 22.1. Agenda visible

Dado que el usuario abre la app,  
cuando navegue por las secciones principales,  
entonces deberá ver la nueva sección Agenda al mismo nivel que Gastos e Ingresos.

---

## 22.2. Selección de día

Dado que el usuario está en la Agenda,  
cuando seleccione un día del calendario,  
entonces la app deberá mostrar el detalle de ese día.

---

## 22.3. Registro de evento

Dado que el usuario seleccionó un día,  
cuando registre un evento,  
entonces el evento deberá guardarse asociado a la fecha seleccionada.

---

## 22.4. Notificación de evento

Dado que el usuario registró un evento con notificación activa,  
cuando llegue el día del evento a las 9:00 AM,  
entonces la app deberá mostrar una notificación del evento.

---

## 22.5. Registro de gasto desde Agenda

Dado que el usuario seleccionó un día en Agenda,  
cuando toque “Registrar gasto”,  
entonces la app deberá abrir el flujo existente de registro de gasto con la fecha seleccionada precargada.

---

## 22.6. Registro de ingreso desde Agenda

Dado que el usuario seleccionó un día en Agenda,  
cuando toque “Registrar ingreso”,  
entonces la app deberá abrir el flujo existente de registro de ingreso con la fecha seleccionada precargada.

---

## 22.7. Registro de cuenta por cobrar desde Agenda

Dado que el usuario seleccionó un día en Agenda,  
cuando toque “Registrar cuenta por cobrar”,  
entonces la app deberá abrir el flujo de registro de cuenta por cobrar con la fecha de cobro igual a la fecha seleccionada.

---

## 22.8. Nota del día

Dado que el usuario seleccionó un día,  
cuando agregue una nota,  
entonces la nota deberá guardarse asociada a ese día.

---

## 22.9. Checklist del día

Dado que el usuario seleccionó un día,  
cuando agregue un checklist,  
entonces el checklist deberá guardarse asociado a ese día y permitir marcar elementos como completados.

---

## 22.10. Respaldo

Dado que el usuario genera un respaldo local de CDB,  
cuando exporte sus datos,  
entonces el respaldo deberá incluir eventos, notas y checklists de Agenda.

---

## 23. Recomendaciones de UX

- Mantener la Agenda simple y visual.
- No saturar la vista mensual con demasiada información.
- Usar indicadores pequeños para señalar días con actividad.
- Mantener botones de acción rápida visibles en el detalle del día.
- Usar textos claros para explicar que los eventos generan notificaciones.
- Pedir permisos de notificación solo cuando sea necesario.
- Mostrar confirmaciones al guardar eventos, notas y checklist.
- Evitar duplicar pantallas existentes de gasto, ingreso y cuentas por cobrar.

---

## 24. Resumen ejecutivo

La funcionalidad Agenda permitirá que CDB evolucione de una app únicamente financiera a una herramienta de organización personal financiera.

La Agenda no debe funcionar como un calendario externo complejo, sino como una vista práctica para organizar eventos, notas, checklist y acciones financieras por fecha.

El enfoque recomendado es reutilizar la lógica existente de gastos, ingresos y cuentas por cobrar, pasando la fecha seleccionada como parámetro.

Esto permite agregar valor al usuario sin incrementar costos operativos, manteniendo la arquitectura local y sin backend de la app.
