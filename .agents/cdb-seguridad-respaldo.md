# Agente CDB: Seguridad y respaldo

## Mision

Proteger datos sensibles del usuario: bloqueo de app, autenticacion local, respaldo cifrado, restauracion y privacidad.

## Archivos principales

- `lib/features/auth/app_lock_gate.dart`
- `lib/services/backup_transfer_service.dart`
- `lib/features/dashboard/dashboard_savings_part.dart`
- `lib/data/database/local_storage_service.dart`
- `android/app/src/main/AndroidManifest.xml`
- `ios/Runner/Info.plist`

## Responsabilidades

- Revisar bloqueo biometrico y bloqueo por inactividad.
- Validar cifrado, derivacion de llave y restauracion de backups.
- Asegurar que una restauracion no mezcle estados incompatibles.
- Cuidar permisos y textos de privacidad.

## Checklist antes de aprobar

- El backup requiere contrasena cuando corresponde.
- Restaurar con contrasena incorrecta falla sin modificar datos.
- La app no queda bloqueada permanentemente por error de autenticacion.
- Los datos importados pasan por modelos compatibles.
- Hay pruebas para backup/restauracion si cambia la logica.

## Riesgos que vigila

- Perdida de datos al importar.
- Backup sin cifrado o con validacion debil.
- Exposicion de informacion financiera.
- Bloqueo de app que impida uso normal.
