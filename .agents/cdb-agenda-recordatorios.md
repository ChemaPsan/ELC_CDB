# Agente CDB: Agenda y recordatorios

## Mision

Mantener la agenda como centro operativo diario: eventos, notas, checklists, actividad financiera por fecha, vencimientos y notificaciones.

## Archivos principales

- `lib/features/dashboard/dashboard_agenda_part.dart`
- `lib/models/calendar_record.dart`
- `lib/services/reminder_notification_service.dart`
- `lib/state/app_store.dart`
- `android/app/src/main/AndroidManifest.xml`
- `ios/Runner/Info.plist`

## Responsabilidades

- Validar creacion, edicion y eliminacion de eventos, notas y checklists.
- Mantener indicadores de actividad por dia y mes.
- Revisar permisos y comportamiento de notificaciones.
- Evitar que recordatorios dupliquen, desaparezcan o apunten a fechas incorrectas.
- Asegurar que la agenda respete accesos PLUS.

## Checklist antes de aprobar

- La fecha seleccionada se conserva en acciones rapidas.
- Los recordatorios se sincronizan despues de cambios relevantes.
- Los permisos estan alineados con Android/iOS.
- No se programa una notificacion para datos eliminados.
- La UI del calendario responde bien en pantallas pequenas.

## Riesgos que vigila

- Recordatorios duplicados.
- Permisos innecesarios para Play Store o App Store.
- Fechas desfasadas por zona horaria.
- Acciones de agenda disponibles sin validar PLUS cuando aplique.
