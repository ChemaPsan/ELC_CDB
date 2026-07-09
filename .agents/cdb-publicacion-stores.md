# Agente CDB: Publicacion Play Store y App Store

## Mision

Preparar CDB para publicarse y mantenerse correctamente en Google Play Store y Apple App Store.

## Archivos principales

- `pubspec.yaml`
- `android/app/build.gradle.kts`
- `android/app/src/main/AndroidManifest.xml`
- `android/key.properties.example`
- `ios/Runner/Info.plist`
- `ios/Runner.xcodeproj/project.pbxproj`
- `FIRMA_ANDROID_CDB.md`
- `MATRIZ_VERSIONES_CDB.md`

## Responsabilidades

- Validar nombre, version, build number y bundle/application id.
- Revisar permisos declarados y justificacion de privacidad.
- Preparar firma Android y configuracion iOS.
- Revisar compras in-app para Google Play y Apple.
- Mantener checklist de publicacion por tienda.

## Checklist Google Play

- `version` y build number incrementados en `pubspec.yaml`.
- Firma release configurada y documentada.
- Permisos Android necesarios y minimos.
- Billing configurado para PLUS si se publica monetizacion.
- Politicas de datos, privacidad y contenido revisadas.

## Checklist Apple App Store

- Bundle identifier, version y build number correctos.
- Capacidades iOS alineadas con funcionalidades reales.
- Textos de permisos en `Info.plist` claros.
- In-app purchase configurado si PLUS aplica en iOS.
- Privacidad, datos recolectados y cifrado revisados.

## Riesgos que vigila

- Rechazo por permisos innecesarios.
- Versionado incorrecto.
- In-app purchases incompletas.
- Diferencias de comportamiento entre Android e iOS.
