# Trazabilidad CDB

Este archivo documenta cada cambio realizado al proyecto Cuentas de Bolsillo.

La trazabilidad es obligatoria para cambios funcionales, visuales, tecnicos, de dependencias, permisos, versionado, publicacion, documentacion operativa o reglas de negocio.

## Como registrar un cambio

Usar una entrada nueva al inicio de la seccion "Historial".

### Plantilla

```md
## YYYY-MM-DD - Titulo breve del cambio

- Autor/agente: Nombre o agente responsable.
- Agentes consultados: Lista de agentes especialistas usados.
- Tipo de cambio: Funcional | UI/UX | Arquitectura | Pruebas | Documentacion | Publicacion | Configuracion | Seguridad.
- Archivos modificados:
  - `ruta/al/archivo`
- Motivo:
  - Por que se hizo el cambio.
- Resumen tecnico:
  - Que se cambio a nivel de codigo o documentacion.
- Impacto esperado:
  - Que comportamiento debe cambiar o conservarse.
- Riesgo:
  - Bajo | Medio | Alto, con una frase de razon.
- Validacion:
  - Comandos ejecutados, pruebas manuales o motivo por el que no aplican.
- Resultado:
  - Correcto | Parcial | Pendiente.
- Pendientes:
  - Seguimientos necesarios o `Ninguno`.
```

## Reglas

- No borrar entradas anteriores.
- Si se corrige un cambio previo, crear una entrada nueva que lo referencie.
- Si una validacion no pudo ejecutarse, documentar la causa.
- Si se modifica una regla de negocio, mencionar el agente especialista relacionado.
- Si se modifica versionado o publicacion, mencionar el agente de Publicacion Play Store y App Store.

## Historial

## 2026-07-27 - Version 1.2.8+24 para Google Play

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; UI/UX Flutter; Monetizacion PLUS; Reportes y exportaciones; Publicacion Play Store y App Store; Calidad y pruebas.
- Tipo de cambio: Funcional | UI/UX | Pruebas | Publicacion.
- Archivos modificados:
  - `lib/features/dashboard/catalog_pdf_service.dart`
  - `lib/features/dashboard/dashboard_catalog_part.dart`
  - `lib/features/dashboard/dashboard_screen.dart`
  - `lib/utils/app_text.dart`
  - `test/local_catalog_flow_test.dart`
  - `pubspec.yaml`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Preparar la siguiente version para liberacion en Google Play, incorporando el envio del PDF de catalogo y corrigiendo la apertura local de Catalogo desde el menu de modulos.
- Resumen tecnico:
  - Se agrego `shareCatalogPdf` al servicio de PDF de Catalogo usando `SharePlus.instance.share` con `XFile.fromData` y `mimeType: application/pdf`.
  - La pantalla de Catalogo ahora expone la accion `Enviar PDF` junto a exportar PDF.
  - Se corrigio la lectura de acceso PLUS del item Catalogo dentro del `PopupMenuButton` usando `listen: false`.
  - Se agregaron textos ES/EN para enviar PDF y texto de compartido.
  - Se agrego una prueba de widget para validar el flujo menu de modulos -> Catalogo -> acciones de PDF.
  - Se incremento la version a `1.2.8+24`.
- Impacto esperado:
  - Usuarios PLUS pueden abrir Catalogo desde modulos y compartir el PDF de productos/servicios desde Android/iOS/Web compatibles.
  - La version gratis conserva los modulos acordados sin desbloquear funciones PLUS.
  - El flujo de compra/restauracion PLUS y el producto `cdb_plus_lifetime` no cambian.
- Riesgo:
  - Bajo-medio. Toca exportacion/compartido de PDF y navegacion de Catalogo, pero no modifica persistencia, pagos, Billing ni reglas financieras.
- Validacion:
  - `flutter pub get`
  - `dart format lib/features/dashboard/catalog_pdf_service.dart lib/features/dashboard/dashboard_catalog_part.dart lib/features/dashboard/dashboard_screen.dart lib/utils/app_text.dart test/local_catalog_flow_test.dart`
  - Revision de `MATRIZ_VERSIONES_CDB.md`: ventas, catalogo/fotos/PDF, respaldo, agenda, ahorros, cuentas por cobrar y estados de cuenta siguen como PLUS.
  - `flutter test` con 17 pruebas correctas.
  - `flutter analyze` conserva 33 avisos preexistentes; no reporta errores nuevos del cambio.
  - Verificacion de Billing: `in_app_purchase_android 0.5.0` sigue declarando `com.android.billingclient:billing:8.0.0`.
  - `JAVA_HOME=/home/chema/.local/share/cdb-tools/jdk17 PATH=/home/chema/.local/share/cdb-tools/jdk17/bin:$PATH flutter build appbundle --release` genero `build/app/outputs/bundle/release/app-release.aab` de 50.8 MB.
- Resultado:
  - Correcto.
- Pendientes:
  - Subir `build/app/outputs/bundle/release/app-release.aab` a Google Play Console y validar manualmente el share sheet en Android real.

## 2026-07-27 - Correccion de apertura de Catalogo desde modulos

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; UI/UX Flutter; Monetizacion PLUS; Calidad y pruebas.
- Tipo de cambio: Funcional | UI/UX | Pruebas.
- Archivos modificados:
  - `lib/features/dashboard/dashboard_screen.dart`
  - `test/local_catalog_flow_test.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Corregir que al tocar el boton de modulos no se pudiera visualizar correctamente la opcion/pantalla de Catalogo en local.
- Resumen tecnico:
  - Se cambio la lectura de acceso PLUS del item Catalogo en el `PopupMenuButton` para usar `_canUseFeature(..., listen: false)`.
  - El problema era que el menu evaluaba `context.watch` desde el callback del popup, fuera del ciclo de build permitido por Provider.
  - Se agrego una prueba de widget que abre el menu de modulos, selecciona Catalogo y valida que aparecen las acciones `Agregar producto/servicio`, `Exportar catalogo PDF` y `Enviar PDF`.
- Impacto esperado:
  - El icono original de modulos conserva su estetica previa y ahora permite abrir Catalogo correctamente en local.
- Riesgo:
  - Bajo. Cambio acotado a la lectura de Provider en el item del menu; no modifica compras, persistencia, PDF ni reglas financieras.
- Validacion:
  - `dart format lib/features/dashboard/dashboard_screen.dart test/local_catalog_flow_test.dart`
  - `flutter test test/local_catalog_flow_test.dart` con 1 prueba correcta.
  - `flutter test` con 17 pruebas correctas.
- Resultado:
  - Correcto.
- Pendientes:
  - Validar manualmente el share sheet en Android real, porque Linux no soporta compartir archivos con `share_plus`.

## 2026-07-27 - Restauracion visual del boton de modulos

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; UI/UX Flutter; Calidad y pruebas.
- Tipo de cambio: UI/UX.
- Archivos modificados:
  - `lib/features/dashboard/dashboard_screen.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Revertir el cambio visual que mostraba el texto `Mas modulos`, porque alteraba la estetica original y no resolvia el problema real de apertura/visualizacion del modulo.
- Resumen tecnico:
  - El acceso de modulos volvio a ser el boton cuadrado compacto con `Icons.menu_rounded`, ancho 42 y sin texto visible.
  - Se conserva la logica previa de `PopupMenuButton` para seleccionar Ventas o Catalogo.
- Impacto esperado:
  - La barra principal recupera la apariencia anterior, sin una pestana o boton textual de `Mas modulos`.
- Riesgo:
  - Bajo. Reversion acotada al widget visual del boton; no toca compras, PLUS, catalogo, PDF ni persistencia.
- Validacion:
  - `dart format lib/features/dashboard/dashboard_screen.dart`
  - `flutter test` con 16 pruebas correctas.
- Resultado:
  - Correcto.
- Pendientes:
  - Validar el problema original de por que al seleccionar el menu no se ve el modulo en local.

## 2026-07-27 - Boton visible de Mas modulos

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; UI/UX Flutter; Monetizacion PLUS; Calidad y pruebas.
- Tipo de cambio: UI/UX.
- Archivos modificados:
  - `lib/features/dashboard/dashboard_screen.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Hacer mas visible el acceso a Ventas y Catalogo desde la barra principal del dashboard, ya que el boton anterior solo mostraba un icono de menu y podia pasar desapercibido en local.
- Resumen tecnico:
  - El boton de modulos ahora muestra icono y texto `Mas modulos` en pantallas con espacio suficiente.
  - En pantallas muy angostas conserva el formato compacto con icono para proteger el ancho de las tabs.
  - No se modificaron reglas de acceso PLUS ni navegacion interna de Ventas/Catalogo.
- Impacto esperado:
  - El usuario puede identificar con claridad donde abrir Catálogo para exportar o compartir el PDF.
- Riesgo:
  - Bajo. Cambio acotado al layout del boton de modulos; no afecta persistencia, compras ni reglas financieras.
- Validacion:
  - `dart format lib/features/dashboard/dashboard_screen.dart`
  - `flutter test` con 16 pruebas correctas.
- Resultado:
  - Correcto.
- Pendientes:
  - Validar visualmente en navegador o dispositivo real que el ancho del boton conviva bien con las tabs.

## 2026-07-21 - Recomendaciones Play Console version anterior

- Autor/agente: Codex.
- Agentes consultados: Publicacion Play Store y App Store; UI/UX Flutter; Calidad y pruebas; Arquitectura y estado.
- Tipo de cambio: Publicacion | Configuracion | Calidad tecnica.
- Archivos modificados:
  - `android/app/build.gradle.kts`
  - `android/app/proguard-rules.pro`
  - `pubspec.yaml`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Revisar las cuatro acciones recomendadas de Google Play Console para la version `1.2.6+22` antes de cerrar la nueva version.
- Resumen tecnico:
  - Las recomendaciones de edge-to-edge ya estaban cubiertas en la version actual mediante `enableEdgeToEdge()` en `MainActivity` y `SystemUiMode.edgeToEdge` en Flutter.
  - Se retiro `assets/images/logo.png` del empaquetado Flutter porque no se usa en `lib/` y pesaba 1.2 MB como asset declarado.
  - Se activo R8 en release con `isMinifyEnabled = true`, `isShrinkResources = true` y `proguard-android-optimize.txt`.
  - Se agrego `android/app/proguard-rules.pro` como archivo de reglas del proyecto.
- Impacto esperado:
  - El bundle final reduce assets no usados y aplica optimizacion de codigo/recursos Android en release.
  - Las recomendaciones de Play Console deberian reducirse tras subir y reescanear el nuevo `.aab`.
- Riesgo:
  - Medio-bajo. R8 puede revelar reglas faltantes en plugins, por eso se valida con build release completo.
- Validacion:
  - `flutter pub get`
  - `flutter test` con 16 pruebas correctas.
  - `flutter analyze` conserva 33 avisos preexistentes del proyecto; no reporta errores nuevos.
  - `JAVA_HOME=/home/chema/.local/share/cdb-tools/jdk17 PATH=/home/chema/.local/share/cdb-tools/jdk17/bin:$PATH flutter build appbundle --release` genero `build/app/outputs/bundle/release/app-release.aab` de 50.8 MB con R8/resource shrinking activo.
- Resultado:
  - Correcto.
- Pendientes:
  - Revisar Play Console despues de subir el bundle, porque las recomendaciones dependen del reescaneo de Google.

## 2026-07-21 - Catalogo como modulo PLUS

- Autor/agente: Codex.
- Agentes consultados: Monetizacion PLUS; Nuevos modulos; UI/UX Flutter; Arquitectura y estado; Calidad y pruebas.
- Tipo de cambio: Monetizacion | Funcional | UI/UX | Documentacion | Publicacion.
- Archivos modificados:
  - `lib/services/entitlement_service.dart`
  - `lib/features/dashboard/dashboard_screen.dart`
  - `lib/features/dashboard/dashboard_catalog_part.dart`
  - `lib/utils/app_text.dart`
  - `MATRIZ_VERSIONES_CDB.md`
  - `DETALLE_NEGOCIO_CDB.md`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Definir Catalogo, fotos locales y exportacion PDF de catalogo como funcionalidades PLUS antes de cerrar la version.
- Resumen tecnico:
  - Se agrego `AppFeature.catalog` al servicio de permisos PLUS.
  - El menu de modulos muestra Catálogo con etiqueta PLUS cuando no hay compra activa.
  - La pantalla de Catálogo valida PLUS al abrir y muestra el scaffold de bloqueo si no hay acceso.
  - Se agrego Catálogo a los beneficios de la hoja de desbloqueo PLUS.
  - La matriz comercial marca Catálogo, foto local y exportacion PDF de catalogo como PLUS.
- Impacto esperado:
  - Usuarios sin PLUS no pueden administrar ni exportar catálogos.
  - Usuarios PLUS conservan el flujo completo de catálogo, fotos locales y PDF.
- Riesgo:
  - Bajo-medio. Cambio acotado a permisos de monetizacion y documentacion; no modifica persistencia ni procesamiento de imagenes.
- Validacion:
  - `dart format lib/services/entitlement_service.dart lib/features/dashboard/dashboard_screen.dart lib/features/dashboard/dashboard_catalog_part.dart lib/utils/app_text.dart`
  - `flutter test` con 16 pruebas correctas.
  - `flutter analyze` conserva 33 avisos preexistentes del proyecto; no reporta errores nuevos.
  - `JAVA_HOME=/home/chema/.local/share/cdb-tools/jdk17 PATH=/home/chema/.local/share/cdb-tools/jdk17/bin:$PATH flutter build appbundle --release` regenero `build/app/outputs/bundle/release/app-release.aab` de 51.9 MB.
- Resultado:
  - Correcto.
- Pendientes:
  - Ninguno.

## 2026-07-21 - Actualizacion Play Billing Library 8

- Autor/agente: Codex.
- Agentes consultados: Monetizacion PLUS; Publicacion Play Store y App Store; Calidad y pruebas; Arquitectura y estado.
- Tipo de cambio: Dependencias | Monetizacion | Publicacion | Configuracion.
- Archivos modificados:
  - `pubspec.yaml`
  - `pubspec.lock`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Atender la notificacion de Google Play Console que exige usar Google Play Billing Library 8.0.0 o posterior antes del 31 de agosto de 2026.
- Resumen tecnico:
  - Se actualizo `in_app_purchase` de `3.2.3` a `3.3.0`.
  - Se agrego `in_app_purchase_android: ^0.5.0` como dependencia directa para fijar la implementacion Android con `com.android.billingclient:billing:8.0.0`.
  - Se verifico que `in_app_purchase_android-0.5.0/android/build.gradle.kts` declara `implementation("com.android.billingclient:billing:8.0.0")`.
  - Se actualizo la version de app a `1.2.7+23` para permitir subir un nuevo bundle a Google Play.
  - No se modifico el flujo funcional de compra/restauracion PLUS.
- Impacto esperado:
  - El nuevo bundle Android cumple el requisito de Google Play Billing Library 8.0.0+.
  - La compra unica PLUS conserva el flujo existente mediante `InAppPurchase`.
- Riesgo:
  - Medio. Toca dependencias de facturacion y publicacion; el uso actual no llama APIs removidas como `queryPurchaseHistory`.
- Validacion:
  - `flutter pub get`
  - `flutter test` con 16 pruebas correctas.
  - `flutter analyze` conserva 33 avisos preexistentes del proyecto; no reporta errores nuevos.
  - `rg -n "queryPurchaseHistory|queryPurchaseHistoryAsync|InAppPurchaseAndroidPlatformAddition|in_app_purchase_android" lib test android pubspec.yaml pubspec.lock`
  - `JAVA_HOME=/home/chema/.local/share/cdb-tools/jdk17 PATH=/home/chema/.local/share/cdb-tools/jdk17/bin:$PATH ./gradlew assembleDebug --stacktrace` con `BUILD SUCCESSFUL`.
  - `JAVA_HOME=/home/chema/.local/share/cdb-tools/jdk17 PATH=/home/chema/.local/share/cdb-tools/jdk17/bin:$PATH flutter build appbundle --release` genero `build/app/outputs/bundle/release/app-release.aab` de 51.9 MB.
- Resultado:
  - Correcto.
- Pendientes:
  - Subir `build/app/outputs/bundle/release/app-release.aab` a Google Play Console para que la advertencia se reevalúe.

## 2026-07-21 - Fotos locales para Catalogo

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Nuevos modulos; UI/UX Flutter; Reportes y exportaciones; Seguridad y respaldo; Publicacion Play Store y App Store; Calidad y pruebas.
- Tipo de cambio: Funcional | UI/UX | Arquitectura | Seguridad | Configuracion | Publicacion | Pruebas.
- Archivos modificados:
  - `pubspec.yaml`
  - `pubspec.lock`
  - `android/app/src/main/AndroidManifest.xml`
  - `ios/Runner/Info.plist`
  - `lib/services/catalog_image_service.dart`
  - `lib/services/backup_transfer_service.dart`
  - `lib/models/catalog_item_record.dart`
  - `lib/state/app_store.dart`
  - `lib/features/dashboard/catalog_pdf_service.dart`
  - `lib/features/dashboard/dashboard_catalog_part.dart`
  - `lib/features/dashboard/dashboard_screen.dart`
  - `lib/utils/app_text.dart`
  - `DETALLE_NEGOCIO_CDB.md`
  - `MATRIZ_VERSIONES_CDB.md`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Permitir que cada producto o servicio del catalogo tenga una foto tomada con camara o cargada desde galeria, manteniendo todo el procesamiento local.
- Resumen tecnico:
  - Se agregaron `image_picker`, `path_provider` e `image`.
  - Se creo `CatalogImageService` para leer imagen, corregir orientacion, redimensionar a maximo 900 px, comprimir JPG y guardar copia privada local.
  - El formulario de Catalogo permite tomar foto, elegir desde galeria y quitar foto.
  - La lista y el PDF renderizan la foto local con fallback al icono del tipo de elemento.
  - El respaldo cifrado incluye las fotos optimizadas y al restaurar las reescribe en almacenamiento local privado.
  - Se agregaron permisos Android de camara opcional y textos iOS de camara/galeria para futura publicacion Apple.
- Impacto esperado:
  - El usuario puede enriquecer el catalogo con fotos sin subir datos a ningun servicio externo.
  - Las imagenes ocupan menos espacio por redimensionado y compresion local.
- Riesgo:
  - Medio. Agrega dependencias, permisos nativos y manejo de archivos locales; no modifica reglas financieras.
- Validacion:
  - `flutter pub get`
  - `dart format lib/services/catalog_image_service.dart lib/services/backup_transfer_service.dart lib/models/catalog_item_record.dart lib/state/app_store.dart lib/features/dashboard/catalog_pdf_service.dart lib/features/dashboard/dashboard_catalog_part.dart lib/features/dashboard/dashboard_screen.dart lib/utils/app_text.dart test/widget_test.dart`
  - `flutter test` con 16 pruebas correctas.
  - `flutter analyze` conserva 33 avisos preexistentes del proyecto; no reporta avisos nuevos del modulo Catalogo/fotos.
  - `JAVA_HOME=/home/chema/.local/share/cdb-tools/jdk17 PATH=/home/chema/.local/share/cdb-tools/jdk17/bin:$PATH ./gradlew assembleDebug --stacktrace` con `BUILD SUCCESSFUL`.
- Resultado:
  - Correcto.
- Pendientes:
  - Validar manualmente en dispositivo Android real el flujo de camara y galeria.

## 2026-07-21 - Modulo Catalogo de productos y servicios

- Autor/agente: Codex.
- Agentes consultados: Nuevos modulos; Arquitectura y estado; UI/UX Flutter; Reportes y exportaciones; Seguridad y respaldo; Calidad y pruebas.
- Tipo de cambio: Funcional | UI/UX | Arquitectura | Documentacion | Pruebas.
- Archivos modificados:
  - `lib/models/catalog_item_record.dart`
  - `lib/data/database/local_storage_service.dart`
  - `lib/state/app_store.dart`
  - `lib/features/dashboard/catalog_pdf_service.dart`
  - `lib/features/dashboard/dashboard_catalog_part.dart`
  - `lib/features/dashboard/dashboard_screen.dart`
  - `lib/utils/app_text.dart`
  - `test/widget_test.dart`
  - `MATRIZ_VERSIONES_CDB.md`
  - `DETALLE_NEGOCIO_CDB.md`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Agregar un modulo junto a Ventas para que el usuario cree catalogos basicos de productos y servicios y pueda compartirlos como PDF.
- Resumen tecnico:
  - Se agrego `CatalogItemRecord` con soporte JSON y campo `imagePath` opcional reservado para fase 2.
  - Se conecto el catalogo a `PersistedAppState`, `LocalStorageService`, backup/restauracion y `AppStore`.
  - Se agrego pantalla de Catalogo con alta, edicion, eliminacion, activacion/inactivacion, metricas y exportacion PDF.
  - Se agregaron textos bilingues y documentacion del modulo como funcionalidad gratuita.
- Impacto esperado:
  - Los usuarios pueden administrar un catalogo simple sin afectar ventas, ingresos, deudas, gastos ni utilidad.
  - El PDF incluye solo productos y servicios activos.
- Riesgo:
  - Medio-bajo. Agrega persistencia nueva y PDF, pero no modifica reglas financieras ni movimientos existentes.
- Validacion:
  - `dart format lib/models/catalog_item_record.dart lib/data/database/local_storage_service.dart lib/state/app_store.dart lib/features/dashboard/catalog_pdf_service.dart lib/features/dashboard/dashboard_catalog_part.dart lib/features/dashboard/dashboard_screen.dart lib/utils/app_text.dart test/widget_test.dart`
  - `flutter test` con 16 pruebas correctas.
  - `flutter analyze` conserva 33 avisos preexistentes del proyecto; no reporta avisos nuevos del modulo Catalogo.
- Resultado:
  - Correcto.
- Pendientes:
  - Ninguno. La fase 2 de fotos quedo registrada en una entrada posterior.

## 2026-07-19 - Blindaje de accesos PLUS

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Monetizacion PLUS; Agenda y recordatorios; Calidad y pruebas.
- Tipo de cambio: Funcional | UI/UX | Monetizacion.
- Archivos modificados:
  - `lib/features/dashboard/dashboard_agenda_part.dart`
  - `lib/features/dashboard/dashboard_movements_part.dart`
  - `lib/features/dashboard/dashboard_savings_part.dart`
  - `lib/features/dashboard/dashboard_screen.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Revisar que la version vigente conserve bloqueos PLUS y cerrar rutas directas que pudieran abrir funciones premium sin compra.
- Resumen tecnico:
  - El contador de cuentas por cobrar dentro de Agenda ahora pasa por `AppFeature.receivables` antes de abrir el detalle.
  - Se agrego un scaffold de bloqueo reutilizable para pantallas premium.
  - Ahorros, respaldo, estados de cuenta y detalle de cuentas por cobrar validan PLUS al construir la pantalla, aun si se abren desde una ruta futura no protegida.
- Impacto esperado:
  - Las funciones premium siguen requiriendo compra/restauracion PLUS antes de consultar o ejecutar sus pantallas principales.
  - Las funciones gratuitas existentes, incluidos ingresos, gastos y cuentas por pagar, se conservan disponibles.
- Riesgo:
  - Bajo. Cambio acotado a validaciones de acceso y pantalla de bloqueo; no modifica persistencia ni reglas financieras.
- Validacion:
  - `dart format lib/features/dashboard/dashboard_agenda_part.dart lib/features/dashboard/dashboard_movements_part.dart lib/features/dashboard/dashboard_savings_part.dart lib/features/dashboard/dashboard_screen.dart`
  - `flutter test` con 15 pruebas correctas.
  - `flutter analyze` conserva avisos preexistentes del proyecto; reporta 33 issues informativos/warning sin errores nuevos asociados al cambio.
- Resultado:
  - Correcto.
- Pendientes:
  - Ninguno.

## 2026-07-09 - Release Android 1.2.6+22 para Play Console

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Publicacion Play Store y App Store; Monetizacion PLUS; Calidad y pruebas.
- Tipo de cambio: Publicacion | Configuracion | Documentacion.
- Archivos modificados:
  - `pubspec.yaml`
  - `MATRIZ_VERSIONES_CDB.md`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Preparar el siguiente release de produccion para Google Play con un `versionCode` superior al build anterior.
- Resumen tecnico:
  - Se actualizo la version de la app de `1.2.5+21` a `1.2.6+22`.
  - Se alineo la matriz de funcionalidades para marcar `Registro de ventas` como funcionalidad PLUS.
  - Se agrego Ventas al listado de modulos PLUS documentados.
  - Se genero el bundle Android de release en `build/app/outputs/bundle/release/app-release.aab`.
- Impacto esperado:
  - Play Console debe aceptar el nuevo app bundle como una version posterior.
  - La documentacion comercial queda alineada con la app: Ventas permite consulta, pero el registro queda dentro de PLUS.
- Riesgo:
  - Bajo. El cambio funcional ya estaba implementado; este registro solo versiona, documenta y genera el artefacto de publicacion.
- Validacion:
  - `flutter pub get`
  - `flutter test` con 15 pruebas correctas.
  - `flutter analyze` conserva 34 avisos preexistentes; no se identificaron errores nuevos del release.
  - `JAVA_HOME=/home/chema/.local/share/cdb-tools/jdk17 PATH=/home/chema/.local/share/cdb-tools/jdk17/bin:$PATH flutter build appbundle --release` genero `build/app/outputs/bundle/release/app-release.aab` de 51.5 MB.
- Resultado:
  - Correcto.
- Pendientes:
  - Subir `build/app/outputs/bundle/release/app-release.aab` en Play Console y revisar las recomendaciones despues del reescaneo.

## 2026-07-09 - Compatibilidad Android 15 edge-to-edge y notificaciones

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Publicacion Play Store y App Store; Calidad y pruebas.
- Tipo de cambio: Configuracion | Publicacion | Dependencias.
- Archivos modificados:
  - `android/app/src/main/kotlin/com/cdb/cuentasdebolsillo/MainActivity.kt`
  - `android/app/build.gradle.kts`
  - `android/app/src/main/AndroidManifest.xml`
  - `pubspec.yaml`
  - `pubspec.lock`
  - `lib/services/reminder_notification_service.dart`
  - `lib/features/dashboard/dashboard_agenda_part.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Atender recomendaciones de Google Play para apps orientadas a Android 15 / SDK 35, vista de extremo a extremo y APIs obsoletas usadas por dependencias de notificaciones.
- Resumen tecnico:
  - Se habilito `enableEdgeToEdge()` en `MainActivity` con `androidx.activity:activity-ktx:1.10.1`.
  - Se actualizo `flutter_local_notifications` a `22.0.1` y `timezone` a `0.11.1`.
  - Se adapto el servicio de recordatorios a la API con parametros nombrados de la nueva version.
  - Las notificaciones locales pasan a `AndroidScheduleMode.inexactAllowWhileIdle`.
  - Se retiro el permiso `SCHEDULE_EXACT_ALARM` porque ya no se solicitan alarmas exactas.
  - Se ajusto un lint menor en la apertura de movimientos desde Agenda.
- Impacto esperado:
  - La app queda mejor preparada para Android 15, reduce advertencias de Google Play y conserva recordatorios locales sin pedir permisos sensibles innecesarios.
  - No se modifica el modelo de datos ni las bases locales del usuario.
- Riesgo:
  - Medio-bajo. Toca arranque nativo Android y dependencia de notificaciones, pero no cambia persistencia ni reglas financieras.
- Validacion:
  - `flutter pub get`
  - `dart format lib/services/reminder_notification_service.dart lib/features/dashboard/dashboard_agenda_part.dart`
  - `flutter test` con 15 pruebas correctas.
  - `flutter analyze` sin errores nuevos; quedan 34 avisos preexistentes.
  - `JAVA_HOME=/home/chema/.local/share/cdb-tools/jdk17 PATH=/home/chema/.local/share/cdb-tools/jdk17/bin:$PATH ./gradlew assembleDebug --stacktrace` con `BUILD SUCCESSFUL`.
  - `JAVA_HOME=/home/chema/.local/share/cdb-tools/jdk17 PATH=/home/chema/.local/share/cdb-tools/jdk17/bin:$PATH flutter build appbundle --release` genero `build/app/outputs/bundle/release/app-release.aab`.
- Resultado:
  - Correcto.
- Pendientes:
  - Revisar en Google Play Console despues de subir el nuevo `.aab`, porque algunas advertencias pueden depender del reescaneo de dependencias internas de AndroidX o plugins de terceros.

## 2026-07-08 - Ingreso y gasto libres en acciones rapidas de Agenda

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Agenda y recordatorios; Monetizacion PLUS; Finanzas y movimientos; Calidad y pruebas.
- Tipo de cambio: Funcional | UI/UX | Monetizacion.
- Archivos modificados:
  - `lib/features/dashboard/dashboard_agenda_part.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Permitir que las acciones rapidas `Registrar ingreso` y `Registrar gasto` en Agenda sean gratuitas aunque el resto del modulo siga siendo PLUS.
- Resumen tecnico:
  - `_openMovement` abre directamente la hoja de movimiento para `income` y `expense`.
  - `receivable`, eventos, notas y listas conservan el bloqueo PLUS existente.
  - Se retiró la etiqueta PLUS visual solo de los chips de `Registrar ingreso` y `Registrar gasto`.
- Impacto esperado:
  - Usuarios sin PLUS pueden registrar ingresos y gastos desde Agenda sin desbloquear la compra.
- Riesgo:
  - Bajo. Cambio acotado a dos acciones rapidas; no modifica persistencia ni reglas contables.
- Validacion:
  - `dart format lib/features/dashboard/dashboard_agenda_part.dart`
  - `flutter test`
- Resultado:
  - Correcto.
- Pendientes:
  - Ninguno.

## 2026-07-08 - Ventas como modulo PLUS

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Monetizacion PLUS; Finanzas y movimientos; UI/UX Flutter; Calidad y pruebas.
- Tipo de cambio: Funcional | UI/UX | Monetizacion.
- Archivos modificados:
  - `lib/services/entitlement_service.dart`
  - `lib/features/dashboard/dashboard_screen.dart`
  - `lib/features/dashboard/dashboard_sales_part.dart`
  - `lib/features/dashboard/dashboard_savings_part.dart`
  - `lib/utils/app_text.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Convertir Ventas en modulo PLUS y habilitar el registro de ventas solo cuando la compra PLUS este activa.
- Resumen tecnico:
  - Se agrego `AppFeature.sales` al servicio de permisos PLUS.
  - Se agrego Ventas al listado de beneficios de la hoja de desbloqueo PLUS.
  - El menu de modulos conserva Ventas sin etiqueta PLUS.
  - El boton `Registrar venta` muestra la etiqueta PLUS cuando no hay compra activa y abre la hoja de desbloqueo en lugar del formulario.
  - Se mantuvo la consulta/listado de ventas sin bloquear para evitar romper reportes o datos ya existentes.
- Impacto esperado:
  - Usuarios sin PLUS pueden ver el modulo Ventas, pero no registrar nuevas ventas hasta comprar/desbloquear PLUS.
- Riesgo:
  - Bajo-medio. Toca permisos de monetizacion y UI del modulo, sin modificar la persistencia ni la logica contable de ventas.
- Validacion:
  - `dart format lib/services/entitlement_service.dart lib/features/dashboard/dashboard_screen.dart lib/features/dashboard/dashboard_sales_part.dart lib/features/dashboard/dashboard_savings_part.dart lib/utils/app_text.dart`
  - `flutter test`
  - `flutter analyze`
- Resultado:
  - Correcto.
- Pendientes:
  - Ninguno.

## 2026-07-08 - Vencimientos financieros visibles en Agenda

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Agenda y recordatorios; Finanzas y movimientos; UI/UX Flutter; Calidad y pruebas.
- Tipo de cambio: Funcional | UI/UX | Pruebas.
- Archivos modificados:
  - `lib/state/app_store.dart`
  - `lib/features/dashboard/dashboard_agenda_part.dart`
  - `lib/utils/app_text.dart`
  - `test/widget_test.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Mostrar con claridad en Agenda los cobros y pagos programados por fecha de vencimiento sin afectar eventos, notas ni listas.
- Resumen tecnico:
  - Se agrego `ScheduledDebtAgendaItem` y helpers para obtener vencimientos por cobrar/por pagar por dia.
  - El calendario conserva la marca de actividad general y agrega puntos diferenciados para cobros y pagos programados.
  - El detalle del dia muestra secciones de cobros programados y pagos programados antes de eventos, notas y listas.
  - Se agregaron textos bilingues para las nuevas secciones.
  - Se agrego prueba para validar que los vencimientos aparecen por fecha de vencimiento y no por fecha de creacion.
- Impacto esperado:
  - El usuario puede identificar en el calendario que dia debe cobrar o pagar, manteniendo intactas las funciones existentes de Agenda.
- Riesgo:
  - Medio-bajo. Toca Agenda y calculos derivados de deudas, pero no modifica persistencia ni la creacion de eventos, notas, listas o movimientos.
- Validacion:
  - `dart format lib/state/app_store.dart lib/features/dashboard/dashboard_agenda_part.dart lib/utils/app_text.dart test/widget_test.dart`
  - `flutter test`
- Resultado:
  - Correcto.
- Pendientes:
  - Ninguno.

## 2026-07-08 - Validacion y ajuste de guia inicial

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; UI/UX Flutter; Calidad y pruebas.
- Tipo de cambio: UI/UX.
- Archivos modificados:
  - `lib/features/dashboard/dashboard_screen.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Validar que la guia de primer inicio conserve referencias correctas tras agregar Ventas y reorganizar la barra principal.
- Resumen tecnico:
  - Se revisaron los `GlobalKey` de la guia, el `DefaultTabController`, los indices de `animateTo`, los tabs visibles y los fallbacks de ubicacion.
  - Se actualizo el mensaje del paso "Registra movimientos" para indicar que Ventas vive en el menu de modulos.
- Impacto esperado:
  - La guia inicial mantiene marcadores correctos y comunica la ubicacion real del modulo Ventas.
- Riesgo:
  - Bajo. Solo cambia texto de onboarding y conserva las referencias visuales existentes.
- Validacion:
  - Revision de `dashboard_screen.dart` en secciones de guia, tabs y overlay.
  - `dart format lib/features/dashboard/dashboard_screen.dart`
  - `flutter test`
- Resultado:
  - Correcto.
- Pendientes:
  - Ninguno.

## 2026-07-08 - Mejora visual del menu de modulos

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; UI/UX Flutter; Calidad y pruebas.
- Tipo de cambio: UI/UX.
- Archivos modificados:
  - `lib/features/dashboard/dashboard_screen.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Integrar visualmente el menu desplegable de modulos con la identidad CDB y evitar un fondo seco/default.
- Resumen tecnico:
  - Se ajusto el `PopupMenuButton` de modulos con superficie translucida, borde suave, sombra y radio.
  - Se envolvio el item Ventas en un contenedor con gradiente suave y borde de marca.
- Impacto esperado:
  - El menu de modulos se percibe mas pulido y consistente con la app.
- Riesgo:
  - Bajo. Solo cambia presentacion del menu.
- Validacion:
  - `dart format lib/features/dashboard/dashboard_screen.dart`
- Resultado:
  - Correcto.
- Pendientes:
  - Ninguno.

## 2026-07-08 - Limpieza de etiqueta PLUS en pestana Agenda

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; UI/UX Flutter; Calidad y pruebas.
- Tipo de cambio: UI/UX.
- Archivos modificados:
  - `lib/features/dashboard/dashboard_screen.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Mejorar la legibilidad del titulo Agenda en la barra principal.
- Resumen tecnico:
  - Se retiro el badge `PLUS` solamente de la pestana Agenda.
  - Se conserva la marca PLUS dentro del modulo y en las acciones bloqueadas.
  - Se mantuvo el `KeyedSubtree` usado por la guia rapida.
- Impacto esperado:
  - El titulo Agenda se ve completo y la barra principal respira mejor.
- Riesgo:
  - Bajo. No cambia reglas de acceso ni logica funcional.
- Validacion:
  - `dart format lib/features/dashboard/dashboard_screen.dart`
- Resultado:
  - Correcto.
- Pendientes:
  - Ninguno.

## 2026-07-08 - Redistribucion de barra principal y menu de modulos

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Nuevos modulos; UI/UX Flutter; Calidad y pruebas.
- Tipo de cambio: UI/UX | Funcional.
- Archivos modificados:
  - `lib/utils/app_text.dart`
  - `lib/features/dashboard/dashboard_screen.dart`
  - `lib/features/dashboard/dashboard_agenda_part.dart`
  - `lib/features/dashboard/dashboard_sales_part.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Evitar que la pestana Agenda se pierda en la barra principal al agregar Ventas y preparar un punto de acceso para futuros modulos.
- Resumen tecnico:
  - La barra principal vuelve a tener 4 pestanas: Resumen, Ingresos, Gastos y Agenda.
  - Se agrego un boton de menu al inicio de la barra para abrir modulos adicionales.
  - Ventas se movio al menu de modulos y abre en una pantalla propia.
  - Se ajustaron los indices de navegacion de Agenda y de la guia rapida.
- Impacto esperado:
  - Agenda vuelve a ser visible en la navegacion principal.
  - Ventas queda accesible desde un menu extensible para nuevos modulos.
- Riesgo:
  - Bajo. La logica de Ventas no cambia; solo se redistribuye su acceso.
- Validacion:
  - `dart format lib/utils/app_text.dart lib/features/dashboard/dashboard_screen.dart lib/features/dashboard/dashboard_agenda_part.dart lib/features/dashboard/dashboard_sales_part.dart`
  - `flutter analyze`: sin errores; conserva 34 avisos preexistentes.
  - `flutter test`: 14 pruebas aprobadas.
- Resultado:
  - Correcto.
- Pendientes:
  - Revisar visualmente en viewport movil que el menu y las 4 pestanas se vean completos.

## 2026-07-08 - Modulo Ventas y detalle en estados de cuenta

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Nuevos modulos; Finanzas y movimientos; Reportes y exportaciones; UI/UX Flutter; Calidad y pruebas.
- Tipo de cambio: Funcional | UI/UX | Arquitectura | Pruebas.
- Archivos modificados:
  - `lib/models/movement_record.dart`
  - `lib/models/statement_report.dart`
  - `lib/utils/app_text.dart`
  - `lib/state/app_store.dart`
  - `lib/features/dashboard/dashboard_screen.dart`
  - `lib/features/dashboard/dashboard_sales_part.dart`
  - `lib/features/dashboard/dashboard_agenda_part.dart`
  - `lib/features/dashboard/dashboard_details_part.dart`
  - `lib/features/dashboard/dashboard_monthly_part.dart`
  - `lib/features/dashboard/dashboard_movements_part.dart`
  - `lib/features/dashboard/dashboard_savings_part.dart`
  - `lib/features/dashboard/statement_excel_service.dart`
  - `lib/features/dashboard/statement_pdf_service.dart`
  - `DETALLE_NEGOCIO_CDB.md`
  - `MATRIZ_VERSIONES_CDB.md`
  - `test/widget_test.dart`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Agregar el modulo Ventas para registrar ventas de contado como ingresos y ventas a credito como cuentas por cobrar, con detalle en estados de cuenta.
- Resumen tecnico:
  - Se agregaron tipos de movimiento `saleCash` y `saleCredit`.
  - Se agrego `registerSale` en `AppStore`, reutilizando ingresos para contado y cuentas por cobrar para credito.
  - Se agrego la pestana `Ventas/Sales` con formulario bilingue, validacion minima, valores default y layout alineado a CDB.
  - Se agregaron indicadores y seccion de detalle de ventas en estados de cuenta.
  - Se extendieron exportaciones PDF y Excel con detalle de ventas.
  - Se agrego prueba para validar el ruteo de ventas de contado y credito.
  - Se actualizo la documentacion de negocio y matriz de funcionalidades para incluir Ventas.
- Impacto esperado:
  - El usuario puede registrar ventas desde una ventana dedicada.
  - Las ventas de contado impactan ingresos reales.
  - Las ventas a credito crean cuentas por cobrar sin inflar ingresos hasta que se cobren.
  - Estados de cuenta muestran y exportan detalle de ventas del periodo.
- Riesgo:
  - Medio. Se tocaron tipos de movimiento, calculos de resumen, dashboard y exportaciones, aunque se reutilizo la arquitectura existente.
- Validacion:
  - `dart format lib/models/movement_record.dart lib/models/statement_report.dart lib/utils/app_text.dart lib/state/app_store.dart lib/features/dashboard/dashboard_screen.dart lib/features/dashboard/dashboard_agenda_part.dart lib/features/dashboard/dashboard_sales_part.dart lib/features/dashboard/dashboard_details_part.dart lib/features/dashboard/dashboard_monthly_part.dart lib/features/dashboard/dashboard_movements_part.dart lib/features/dashboard/dashboard_savings_part.dart lib/features/dashboard/statement_excel_service.dart lib/features/dashboard/statement_pdf_service.dart test/widget_test.dart`
  - `flutter test`: 14 pruebas aprobadas.
  - `flutter analyze`: sin errores; conserva 34 avisos preexistentes.
  - Hot restart de la app web en `http://127.0.0.1:4300`.
- Resultado:
  - Correcto.
- Pendientes:
  - Revisar visualmente en movil real o viewport pequeno.

## 2026-07-08 - Preflight documental para modulos nuevos

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Nuevos modulos; UI/UX Flutter; Calidad y pruebas.
- Tipo de cambio: Documentacion.
- Archivos modificados:
  - `.agents/README.md`
  - `.agents/cdb-arquitectura-estado.md`
  - `.agents/cdb-ui-ux-flutter.md`
  - `.agents/cdb-nuevos-modulos.md`
  - `AGENTES_CDB.md`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Preparar criterios de arquitectura, identidad visual, localizacion, responsive y pruebas antes de crear un modulo nuevo.
- Resumen tecnico:
  - Se analizo la arquitectura actual basada en `AppStore`, `LocalStorageService`, modelos JSON, Provider, `AppText`, `CdbColors` y pantallas del dashboard.
  - Se creo el agente `Nuevos modulos` con lectura obligatoria, checklist de preimplementacion y reglas visuales/localizacion/responsive.
  - Se enriquecieron los agentes de Arquitectura y UI/UX con reglas especificas para nuevos modulos.
- Impacto esperado:
  - Cualquier modulo futuro debera alinearse con la marca CDB, respetar Espanol/English, tema claro/oscuro, persistencia centralizada y trazabilidad.
- Riesgo:
  - Bajo. Solo modifica documentacion operativa y no afecta codigo de ejecucion.
- Validacion:
  - Revision de `manual_identidad_paleta_morado.md`, `lib/main.dart`, `lib/utils/app_colors.dart`, `lib/utils/app_text.dart`, `lib/state/app_store.dart`, `lib/data/database/local_storage_service.dart` y pantallas del dashboard.
- Resultado:
  - Correcto.
- Pendientes:
  - Cuando se defina el modulo concreto, ejecutar el preflight de `.agents/cdb-nuevos-modulos.md` antes de escribir codigo.

## 2026-07-08 - Arquitecto como orquestador de trazabilidad

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Calidad y pruebas.
- Tipo de cambio: Documentacion.
- Archivos modificados:
  - `.agents/README.md`
  - `.agents/cdb-arquitectura-estado.md`
  - `AGENTES_CDB.md`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Establecer que el agente Arquitectura y estado orquesta a los especialistas y exige documentar cada cambio en trazabilidad.
- Resumen tecnico:
  - Se agrego al agente Arquitectura y estado la responsabilidad de identificar especialistas, exigir trazabilidad y verificar que la entrada este completa antes del cierre.
  - Se actualizo el protocolo general de agentes para activar al arquitecto como orquestador.
- Impacto esperado:
  - Todo cambio futuro tendra un responsable de coordinacion y una entrada documentada en `TRAZABILIDAD_CDB.md`.
- Riesgo:
  - Bajo. Solo modifica documentacion operativa y no afecta codigo de ejecucion.
- Validacion:
  - Revision de los documentos actualizados.
- Resultado:
  - Correcto.
- Pendientes:
  - Ninguno.

## 2026-07-08 - Creacion de agentes especialistas y trazabilidad

- Autor/agente: Codex.
- Agentes consultados: Arquitectura y estado; Finanzas y movimientos; Agenda y recordatorios; Ahorros y metas; Reportes y exportaciones; Seguridad y respaldo; Monetizacion PLUS; UI/UX Flutter; Calidad y pruebas; Publicacion Play Store y App Store.
- Tipo de cambio: Documentacion.
- Archivos modificados:
  - `.agents/README.md`
  - `.agents/cdb-arquitectura-estado.md`
  - `.agents/cdb-finanzas-movimientos.md`
  - `.agents/cdb-agenda-recordatorios.md`
  - `.agents/cdb-ahorros-metas.md`
  - `.agents/cdb-reportes-exportaciones.md`
  - `.agents/cdb-seguridad-respaldo.md`
  - `.agents/cdb-monetizacion-plus.md`
  - `.agents/cdb-ui-ux-flutter.md`
  - `.agents/cdb-calidad-pruebas.md`
  - `.agents/cdb-publicacion-stores.md`
  - `AGENTES_CDB.md`
  - `TRAZABILIDAD_CDB.md`
- Motivo:
  - Definir especialistas para las areas clave de la app y crear una bitacora obligatoria de cambios.
- Resumen tecnico:
  - Se agrego un indice de agentes en `.agents/`, fichas individuales por dominio y un mapa operativo en `AGENTES_CDB.md`.
  - Se agrego la plantilla de trazabilidad y se registro esta primera entrada.
- Impacto esperado:
  - Los futuros cambios podran revisarse con criterios especificos por area y quedar documentados de forma consistente.
- Riesgo:
  - Bajo. Solo agrega documentacion operativa y no modifica codigo de ejecucion.
- Validacion:
  - Revision de estructura del repositorio y lectura de documentos de negocio existentes.
- Resultado:
  - Correcto.
- Pendientes:
  - Usar esta trazabilidad en todos los cambios futuros.
