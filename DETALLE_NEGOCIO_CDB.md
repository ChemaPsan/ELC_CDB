# Cuentas de Bolsillo (CDB) - Detalle de negocio, funcionalidad y valor agregado

## 1. Resumen ejecutivo

Cuentas de Bolsillo (CDB) es una app de control financiero personal y operativo para personas y pequeños negocios que necesitan claridad sobre ingresos, gastos, cuentas por cobrar, cuentas por pagar, pagos parciales, planes de ahorro, agenda, estados de cuenta y respaldo de información.

La app esta diseñada para usuarios que no quieren usar un sistema contable complejo, pero si necesitan entender su flujo de dinero con precisión: cuanto entro, cuanto salió, quien debe, a quien se le debe, que vence este mes, que ya se pago, que falta por cobrar y cual es la utilidad real del periodo.

El valor central de CDB es separar movimientos reales de compromisos programados y conectarlos con una agenda diaria. Esto permite que las compras a crédito, ventas a parcialidades, cuentas pendientes, pagos programados, eventos, notas y tareas no distorsionen la lectura financiera del usuario, pero si queden organizados por fecha.

## 2. Problema que resuelve

Muchos usuarios administran su dinero con notas, libretas, hojas de calculo, chats o memoria. Esto provoca problemas como:

- No saber cuanto ingreso realmente en el día o en el mes.
- Mezclar ingresos reales con cuentas por cobrar aun no cobradas.
- Confundir gastos pagados con deudas a crédito.
- No saber cuanto toca pagar de una compra a crédito durante un periodo.
- Perder el historial de abonos, pagos parciales o saldos pendientes.
- No distinguir entre deuda total, parcialidad programada y pago aplicado.
- No tener una vista diaria para juntar pendientes financieros, eventos, notas y tareas.
- Olvidar actividades relacionadas con cobros, pagos o compromisos del día.
- No tener estados de cuenta simples para revisar periodos.
- No contar con respaldo al cambiar de celular.
- Depender de sistemas demasiado complejos para necesidades cotidianas.

CDB resuelve esto con una experiencia enfocada en operación diaria, control por periodo y lectura clara del flujo.

## 3. Usuarios objetivo

### Usuarios principales

- Microempresarios.
- Comerciantes.
- Vendedores independientes.
- Prestadores de servicios.
- Personas que venden a crédito, fiado o en parcialidades.
- Personas que compran a crédito y quieren controlar pagos.
- Usuarios que manejan préstamos, abonos o compromisos personales.
- Usuarios que quieren ahorrar por metas.
- Personas que necesitan exportar estados de cuenta simples.
- Personas que quieren organizar eventos, notas y pendientes junto con sus registros financieros.

### Casos de uso frecuentes

- Registrar ventas del día.
- Registrar ventas de contado o a crédito.
- Registrar otros ingresos.
- Registrar gastos de contado.
- Registrar gastos a crédito.
- Crear cuentas por cobrar.
- Crear cuentas por pagar.
- Aplicar cobros recibidos.
- Aplicar pagos realizados.
- Distribuir pagos entre registros específicos.
- Consultar saldos pendientes.
- Ver vencimientos del día o del mes.
- Consultar una agenda por día, mes y año.
- Registrar eventos, notas y checklists por fecha.
- Crear movimientos financieros desde una fecha seleccionada en calendario.
- Exportar estado de cuenta en PDF o Excel.
- Respaldar información para cambiar de celular.

## 4. Propuesta de valor

CDB combina control diario, lectura mensual y control de compromisos futuros.

La app permite responder preguntas clave:

- Cuanto ingrese hoy.
- Cuanto ingrese este mes.
- Cuanto gaste de contado.
- Cuanto debo pagar de mis créditos en este periodo.
- Cuanto me deben.
- Cuanto debo.
- Que cobros ya recibí.
- Que pagos ya realice.
- Que parcialidades vencen.
- Que eventos, notas o pendientes tengo en una fecha.
- En que días o meses tengo actividad registrada.
- Cual es mi utilidad del mes.
- Cual es mi utilidad histórica.
- Que información puedo exportar o respaldar.

La app no intenta sustituir un ERP o un sistema contable formal. Su fuerza esta en resolver el control financiero cotidiano de forma clara, visual y accesible.

## 5. Módulos y funcionalidades actuales

### 5.1 Dashboard principal

El dashboard es la vista ejecutiva de la app. Muestra:

- Ingresos del día.
- Otros ingresos.
- Gastos de contado.
- Pago a crédito.
- Ingresos totales mensuales.
- Gastos totales mensuales.
- Cuentas por cobrar pendientes.
- Cuentas por pagar pendientes.
- Ahorros acumulados.
- Agenda por fecha.
- Utilidad del mes.
- Utilidad histórica.
- Acceso a estados de cuenta.
- Acceso a noticias o sitio externo.
- Acceso rápido al registro de movimientos.
- Acceso rápido a agenda, eventos, notas y checklists.

Reglas importantes:

- Ingresos totales y gastos totales son mensuales.
- Los filtros de día u otro día afectan las listas operativas, no los totales mensuales.
- Utilidad del mes = ingresos totales mensuales - gastos totales mensuales.
- Utilidad histórica = ingresos de todo el tiempo - gastos de todo el tiempo.
- Las tarjetas de utilidad son informativas, no accionables.

### 5.2 Filtros de tiempo

La app permite revisar información por:

- Hoy.
- Otro día.
- Mes seleccionado.

Esto permite que el usuario vea operación diaria sin perder la lectura mensual.

### 5.3 Registro de ingresos

La app permite registrar:

- Ventas de contado desde el módulo Ventas.
- Ingresos del día.
- Otros ingresos.

Cada ingreso incluye:

- Monto.
- Concepto.
- Persona, cliente, fuente o referencia.
- Fecha.

Los ingresos alimentan:

- Ingresos del día.
- Otros ingresos.
- Ingresos totales mensuales.
- Utilidad del mes.
- Utilidad histórica.
- Estados de cuenta.

### 5.3.1 Registro de ventas

La app permite registrar ventas desde un módulo dedicado.

Cada venta incluye:

- Monto.
- Detalle o concepto opcional.
- Cliente opcional para ventas de contado.
- Cliente obligatorio solo para ventas a crédito, porque se requiere identificar la cuenta por cobrar.
- Fecha de venta.
- Fecha de próximo cobro y parcialidades cuando la venta es a crédito.

Reglas clave:

- Una venta de contado se registra como ingreso real.
- Una venta a crédito crea una cuenta por cobrar.
- Una venta a crédito no infla ingresos hasta que se registre el cobro.
- Los estados de cuenta muestran un detalle específico de ventas del periodo.

### 5.3.2 Catálogo de productos y servicios

La app permite crear un catálogo básico desde la sección de módulos junto a Ventas.

Cada elemento de catálogo puede incluir:

- Tipo: producto o servicio.
- Nombre.
- Precio.
- Unidad opcional.
- Descripción opcional.
- Foto tomada con cámara o cargada desde galería.
- Estado activo o inactivo.

Reglas clave:

- El catálogo forma parte de CDB PLUS.
- El catálogo no modifica ingresos, ventas, gastos, cuentas por cobrar ni utilidad.
- Solo los elementos activos se incluyen en el PDF de catálogo.
- Las fotos se procesan localmente, se redimensionan y se comprimen antes de guardarse.
- Las fotos se guardan en almacenamiento privado local de la app y se incluyen en el respaldo cifrado.
- El catálogo se guarda dentro del estado local de la app y forma parte del respaldo/restauración.

### 5.4 Otros ingresos y cobros

Los cobros recibidos de cuentas por cobrar se muestran como otros ingresos.

Regla clave:

- Crear una cuenta por cobrar no se considera ingreso.
- El ingreso aparece cuando realmente se registra el cobro.

Esto evita inflar ingresos con dinero que todavía no ha entrado.

### 5.5 Registro de gastos

La app permite registrar:

- Gastos de contado.
- Pago a crédito.

Los gastos de contado impactan directamente los gastos del periodo.

Los pagos a crédito tienen tratamiento especial:

- Al registrar un gasto a crédito, se crea o afecta una cuenta por pagar.
- En la sección de gastos se muestra la parcialidad programada del periodo, no el total de la deuda.
- Los pagos aplicados a cuentas por pagar no se duplican como gastos en el dashboard.
- Las parcialidades programadas son de solo lectura desde gastos.
- Para editar un gasto a crédito, el usuario debe ir a Cuentas por pagar.

Esta regla evita que un gasto grande a crédito distorsione la utilidad mensual.

### 5.6 Cuentas por cobrar

Permite registrar deudas a favor del usuario.

Cada cuenta por cobrar puede tener:

- Persona deudora.
- Concepto.
- Monto total.
- Saldo pendiente.
- Registros independientes.
- Plan de pagos.
- Cobros recibidos.
- Historial de movimientos.

La cuenta puede consolidar varios registros de un mismo deudor sin perder el detalle de cada operación.

### 5.7 Cuentas por pagar

Permite registrar compromisos del usuario hacia terceros.

Cada cuenta por pagar puede tener:

- Persona, proveedor, tarjeta o acreedor.
- Concepto.
- Monto total de deuda.
- Saldo pendiente.
- Registros independientes.
- Plan de pagos.
- Pagos aplicados.
- Historial de movimientos.

Reglas clave:

- Al registrar un gasto a crédito, la cuenta por pagar conserva el total de la deuda.
- El dashboard de gastos muestra solo lo programado para el periodo.
- Aplicar un pago reduce saldo pendiente y actualiza historial.
- El pago aplicado no se muestra como gasto adicional en las listas de gastos.

### 5.8 Planes de pago

CDB maneja planes de pago para cuentas por cobrar y por pagar.

Opciones:

- Plan sugerido: divide el monto en parcialidades mensuales.
- Plan personalizado: permite definir monto y fecha de cada parcialidad.

Beneficios:

- Control de fechas de vencimiento.
- Monto exacto por parcialidad.
- Seguimiento por registro.
- Claridad entre saldo total y pago del periodo.
- Base para notificaciones de vencimiento.

### 5.9 Aplicación de pagos y cobros

Cuando el usuario registra un pago o cobro puede:

- Aplicar un importe total.
- Seleccionar fecha.
- Agregar nota opcional.
- Asignar el importe a registros específicos.
- Distribuir el importe entre varias deudas o cargos.
- Validar que no se pague mas de lo pendiente.
- Validar que el monto asignado coincida con el pago.

Esto permite trazabilidad financiera sin exigir conocimientos contables.

### 5.10 Detalles y edición de movimientos

La app permite revisar detalles diarios y mensuales de:

- Ingresos del día.
- Otros ingresos.
- Gastos de contado.
- Pago a crédito.

Reglas de edición:

- Ingresos y gastos manuales conservan edición y eliminación.
- Cobros de cuentas por cobrar se muestran como solo lectura desde ingresos para no desincronizar la deuda.
- Parcialidades programadas de gastos a crédito son solo lectura.
- Si el usuario intenta editar una parcialidad de gasto a crédito, se muestra aviso indicando que debe ajustarse desde Cuentas por pagar.

### 5.11 Ahorros

La app permite crear planes de ahorro con:

- Nombre de meta.
- Monto objetivo.
- Fecha objetivo.
- Aportaciones.
- Avance acumulado.
- Saldo faltante.
- Indicador de progreso.

Las aportaciones aparecen en estados de cuenta como ahorro del periodo.

### 5.12 Estados de cuenta

CDB genera estados de cuenta por rango de fechas.

Incluyen resumen de:

- Ingresos.
- Gastos.
- Resultado neto.
- Ahorro del periodo.
- Cobros recibidos.
- Pagos realizados.
- Por cobrar del periodo.
- Por pagar del periodo.
- Saldo actual por cobrar.
- Saldo actual por pagar.
- Total de registros.

Secciones:

- Pendientes.
- Programados.
- Movimientos reales.
- Por cobrar del periodo.
- Por pagar del periodo.

Filtros visuales:

- Todo.
- Movimientos reales.
- Programados.
- Pendientes.
- Liquidados.

Nota operativa:

- Los filtros afectan la vista en pantalla.
- La exportación PDF/Excel incluye todos los datos del rango seleccionado para evitar reportes incompletos.

### 5.13 Exportación a PDF y Excel

La app exporta estados de cuenta en:

- PDF.
- Excel.

El Excel incluye hojas separadas:

- Resumen.
- Movimientos.
- Por pagar.
- Por cobrar.

El archivo incluye información útil para revisión, archivo personal o entrega informal a clientes/proveedores.

### 5.14 Respaldo y transferencia

CDB incluye una primera versión de respaldo local cifrado.

Funciones:

- Exportar respaldo.
- Importar respaldo.
- Generar archivo `.cdb`.
- Proteger respaldo con contraseña o PIN.
- Compartir el archivo usando apps externas.
- Seleccionar archivo para restaurar.
- Validar contraseña.
- Validar formato de respaldo.
- Validar versión compatible.
- Reemplazar datos actuales al importar.

Formato de archivo:

```text
cdb_backup_YYYY-MM-DD_HHMM.cdb
```

Seguridad:

- El respaldo no se guarda como JSON abierto.
- La información se comprime y cifra.
- La contraseña no se guarda en la app.
- Si el usuario olvida la contraseña, el respaldo no puede recuperarse.

Compatibilidad esperada:

- Android a Android.
- iPhone a iPhone.
- Android a iPhone.
- iPhone a Android.

Valor comercial:

- El usuario conserva control de sus datos.
- No requiere backend.
- No genera costo operativo para el desarrollador.
- Refuerza privacidad y confianza.

### 5.15 Notificaciones

La app programa recordatorios locales para:

- Cuentas por cobrar.
- Cuentas por pagar.
- Eventos de Agenda.

Reglas:

- Se notifican el día del vencimiento.
- La hora objetivo para cuentas por cobrar y pagar es 10:00 a.m. hora local.
- La hora objetivo para eventos de Agenda es 9:00 a.m. hora local.
- Los textos respetan el idioma configurado en la app.
- Soporta Android e iOS mediante notificaciones locales.

Esto ayuda a reducir olvidos de cobro, pago o eventos importantes del día.

### 5.16 Perfil y configuración

El perfil permite configurar:

- Nombre del usuario.
- Idioma: Español o Inglés.
- Apariencia: sistema, claro u oscuro.

Nombre inicial:

- En primera instalación se usa un nombre genérico: Usuario.
- En actualizaciones se respetan los datos ya guardados.

La sección de perfil también permite borrar datos por secciones:

- Historial de ingresos.
- Gastos de contado.
- Cuentas por cobrar.
- Cuentas por pagar / gastos a crédito.
- Todo el historial operativo.

El borrado por secciones permite reiniciar operación sin reinstalar la app.

### 5.17 Seguridad de acceso

CDB incluye bloqueo mediante autenticación local.

El bloqueo se solicita:

- Al abrir la app.
- Después de un periodo de inactividad.

Beneficio:

- Mejora privacidad de datos financieros.
- No exige crear cuenta.
- No depende de servidores.

### 5.18 Idioma

La app soporta:

- Español.
- Inglés.

El idioma afecta:

- Pantallas.
- Botones.
- Mensajes.
- Notificaciones.
- Estados de cuenta.
- Exportaciones.

### 5.19 Modo claro y modo oscuro

CDB incluye apariencia configurable:

- Claro.
- Oscuro.
- Según sistema.

La UI adapta fondos, textos, campos, bordes y paneles para conservar contraste.

### 5.20 Graficas de tendencia

En pantallas de ingresos y gastos se muestran graficas de los últimos 4 meses, incluyendo el mes actual.

Objetivo:

- Dar contexto visual rápido.
- Evitar secciones vacías.
- Ayudar al usuario a comparar comportamiento mensual.

### 5.21 Agenda / Calendario

CDB incluye una sección de Agenda al mismo nivel que Resumen, Ingresos y Gastos.

La Agenda permite:

- Ver calendario mensual.
- Ver navegación anual por meses.
- Seleccionar un día específico.
- Consultar detalle del día seleccionado.
- Registrar eventos.
- Registrar notas con título y contenido.
- Crear checklists con tareas marcables.
- Registrar ingresos desde una fecha seleccionada.
- Registrar gastos desde una fecha seleccionada.
- Registrar cuentas por cobrar desde una fecha seleccionada.
- Ver indicadores visuales en días con actividad.
- Ver indicadores visuales en meses con actividad dentro de la vista anual.

Tipos de actividad que generan indicadores:

- Eventos.
- Notas.
- Checklists.
- Ingresos.
- Gastos.
- Cuentas por cobrar creadas.
- Fechas programadas de cuentas por cobrar o pagar.

Acciones rápidas:

- Registrar ingreso.
- Registrar gasto.
- Registrar cuenta por cobrar.
- Agregar evento.
- Agregar nota.
- Agregar checklist.

Cuando un día tiene registros financieros, la Agenda muestra un indicador con cantidad en la acción correspondiente. Al seleccionar ese indicador, la app dirige al usuario a la pantalla existente de Ingresos, Gastos o Cuentas por cobrar, filtrada o contextualizada según corresponda.

Reglas de Agenda:

- La fecha seleccionada se usa como fecha base para ingresos, gastos, cuentas por cobrar, eventos, notas y checklists.
- Los eventos pueden tener descripción, hora opcional y notificación.
- Las notificaciones de eventos se programan a las 9:00 a.m. del día del evento.
- Las notas se muestran por título y permiten consultar o editar el contenido.
- Los checklists permiten marcar y desmarcar tareas individuales.
- La Agenda no sincroniza con calendarios externos.
- La Agenda conserva la filosofía local-first de la app.

## 6. Reglas de negocio principales

### 6.1 Totales mensuales

Ingresos totales y gastos totales son mensuales.

Los filtros de día solo afectan listas de operación diaria, no los totales principales.

### 6.2 Utilidad del mes

Utilidad del mes = ingresos totales mensuales - gastos totales mensuales.

### 6.3 Utilidad histórica

Utilidad histórica = ingresos de todo el tiempo - gastos de todo el tiempo.

### 6.4 Ingresos

- Crear cuenta por cobrar no suma ingreso.
- Cobrar cuenta por cobrar si suma como otro ingreso.
- Los ingresos manuales se suman según fecha y tipo.

### 6.5 Gastos

- Gasto de contado suma como gasto real.
- Gasto a crédito crea compromiso de pago.
- En gastos se muestran parcialidades programadas del periodo.
- Pagos aplicados a cuentas por pagar no se duplican como gasto.

### 6.6 Cuentas por cobrar y pagar

- Cada cuenta puede tener múltiples registros.
- Cada registro conserva su propio plan de pagos.
- Los pagos/cobros pueden asignarse a registros específicos.
- El saldo pendiente se calcula con base en pagos aplicados.

### 6.7 Estados de cuenta

- Incluyen movimientos reales y compromisos programados.
- Separan por cobrar y por pagar del periodo.
- Exportan todos los datos del rango seleccionado.

### 6.8 Respaldo

- El respaldo reemplaza datos actuales en la primera versión.
- No combina datos para evitar duplicados.
- Solo se restaura si archivo, versión y contraseña son validos.

### 6.9 Agenda

- La Agenda organiza información por fecha.
- Seleccionar un día define el contexto de las acciones rápidas.
- Registrar ingreso desde Agenda usa la fecha seleccionada como fecha del ingreso.
- Registrar gasto desde Agenda usa la fecha seleccionada como fecha del gasto.
- Registrar cuenta por cobrar desde Agenda usa la fecha seleccionada como fecha base de cobro.
- Los eventos se notifican a las 9:00 a.m. del día del evento si la notificación está activa.
- Las notas requieren título y contenido.
- Los checklists pueden tener título opcional y tareas marcables individualmente.
- Los indicadores visuales muestran actividad en días o meses sin saturar el calendario con detalle.
- Los datos de Agenda se incluyen en el respaldo local cifrado.

## 7. Datos que administra la app

### Movimientos

- Ingreso del día.
- Otro ingreso.
- Gasto de contado.
- Gasto a crédito.
- Cuenta por cobrar creada.
- Cobro recibido.
- Cuenta por pagar creada.
- Pago realizado.
- Aportación a ahorro.

### Deudas / cuentas

- Tipo: por cobrar o por pagar.
- Persona relacionada.
- Concepto.
- Monto total.
- Monto pagado.
- Saldo pendiente.
- Registros independientes.
- Pagos aplicados.

### Registros de deuda

- Concepto.
- Monto.
- Fecha.
- Plan de pagos.
- Parcialidades.

### Perfil

- Nombre.
- Idioma.
- Tema visual.

### Ahorros

- Meta.
- Monto objetivo.
- Fecha objetivo.
- Aportaciones.

### Agenda

- Eventos.
- Fecha del evento.
- Hora opcional del evento.
- Descripción del evento.
- Estado de notificación del evento.
- Notas con título y contenido.
- Checklists con título.
- Elementos de checklist.
- Estado completado/no completado por elemento.
- Fechas asociadas a eventos, notas y checklists.

### Respaldos

- Metadatos de respaldo.
- Versión de respaldo.
- Fecha de creación.
- Datos locales cifrados.

## 8. UI y UX

### 8.1 Principios de experiencia

La app busca ser:

- Clara.
- Directa.
- Operativa.
- Visual.
- No contable.
- Fácil de usar para usuarios no técnicos.

### 8.2 Navegación

La navegación se organiza alrededor de:

- Dashboard principal.
- Registro rápido.
- Detalles de ingresos y gastos.
- Cuentas por cobrar.
- Cuentas por pagar.
- Agenda / Calendario.
- Ahorros.
- Estados de cuenta.
- Perfil.
- Respaldo y transferencia.

### 8.3 Diseño visual

La identidad visual usa:

- Paleta morada/rosa como marca principal.
- Colores semánticos: verde para ingresos, rojo para gastos, amarillo para advertencias.
- Tarjetas para elementos accionables.
- Métricas minimalistas para datos no accionables.
- Iconografía clara.
- Bordes suaves.
- Jerarquía visual por módulos.

### 8.4 Claridad de interacción

La app diferencia entre:

- Elementos accionables.
- Elementos informativos.
- Movimientos editables.
- Movimientos de solo lectura.
- Compromisos programados.
- Movimientos reales.
- Actividades de agenda.
- Acciones de registro y acciones de consulta.

Esto evita que el usuario intente modificar información en el lugar equivocado.

### 8.5 Avisos y mensajes

Los avisos usan un componente flotante global.

Beneficios:

- Se muestran por encima de modales y pantallas secundarias.
- Evitan quedar ocultos detrás de una pestaña o bottom sheet.
- Mantienen color y estilo consistente con la app.

### 8.6 Accesibilidad visual

La app cuida:

- Contraste en modo claro y oscuro.
- Texto legible.
- Evitar solapamientos.
- Tamaños responsivos.
- Pantallas móviles.
- Uso de indicadores pequeños para actividad en calendario sin saturar la vista.

## 9. Seguridad, privacidad y confianza

CDB tiene una filosofía local-first:

- No requiere login.
- No requiere backend.
- No sube datos financieros a servidores propios.
- La información vive en el dispositivo.
- El respaldo se cifra antes de compartirse.
- El acceso se protege con autenticación local.

Esto puede comunicarse comercialmente como:

> Tus datos son tuyos. CDB no los guarda en servidores. Puedes respaldarlos y moverlos cuando quieras mediante un archivo protegido.

## 10. Diferenciadores

- Control simple de finanzas personales y microoperativas.
- Separación entre dinero real y compromisos futuros.
- Cuentas por cobrar y pagar con registros independientes.
- Planes de pago sugeridos y personalizados.
- Agenda integrada por día, mes y año.
- Eventos, notas y checklists relacionados con fechas.
- Accesos rápidos desde calendario para crear ingresos, gastos y cuentas por cobrar.
- Indicadores visuales de actividad diaria y mensual.
- Aplicación de pagos/cobros a registros específicos.
- Estados de cuenta PDF/Excel.
- Respaldo local cifrado sin backend.
- Notificaciones locales de vencimientos.
- Modo claro/oscuro.
- Idioma Español/Inglés.
- Bloqueo con autenticación local.
- Graficas de tendencias mensuales.
- Borrado por secciones.
- UI enfocada en usuarios no contables.

## 11. Oportunidades comerciales

### Segmentos atractivos

- Vendedores por catálogo.
- Comerciantes que venden fiado.
- Talleres.
- Estéticas.
- Servicios técnicos.
- Negocios familiares.
- Repartidores o vendedores independientes.
- Personas que manejan préstamos personales.
- Usuarios que pagan compras a meses.
- Personas que ahorran por metas.

### Mensajes de venta posibles

- Controla lo que cobras, lo que pagas y lo que falta.
- Tu dinero claro, sin sistemas contables complicados.
- Lleva tus cuentas por cobrar y por pagar en el bolsillo.
- Organiza tus cobros, pagos, eventos, notas y pendientes por fecha.
- Convierte tu calendario en una agenda financiera diaria.
- Entiende tu utilidad real del mes.
- Respalda tus datos sin subirlos a servidores.

### Modelos de monetización posibles

- Pago único por versión Pro.
- Freemium con limite de cuentas o exportaciones.
- Funciones premium de reportes avanzados.
- Personalización de marca en PDF/Excel.
- Múltiples perfiles o negocios.
- Respaldo automático premium.
- Sincronización futura opcional.

### Funciones premium futuras

- Múltiples negocios.
- Categorías personalizadas.
- Reportes comparativos avanzados.
- Adjuntar comprobantes o fotos.
- Exportación con logo del negocio.
- Recordatorios configurables.
- Eventos recurrentes en Agenda.
- Sincronización opcional con calendarios externos.
- Categorías o etiquetas para eventos y notas.
- Respaldo automático local.
- Sincronización privada entre dispositivos.
- Importación combinada sin duplicados.

## 12. Riesgos y consideraciones

- El usuario puede olvidar la contraseña del respaldo; debe comunicarse claramente que no se puede recuperar.
- El archivo de respaldo debe guardarse en un lugar seguro.
- Al no tener backend, la app depende de que el usuario respalde manualmente.
- La Agenda no sustituye un calendario externo colaborativo; su enfoque es organización local financiera y operativa.
- Los eventos recurrentes y sincronización con calendarios externos quedan como mejoras futuras.
- Si se orienta a negocios mas formales, podrían requerirse categorías fiscales.
- La simplicidad es parte del valor; agregar demasiadas funciones puede afectar adopción.
- iOS debe validarse en entorno Apple para compilaciones finales y permisos específicos.

## 13. Posicionamiento sugerido

CDB puede posicionarse como:

> Una app sencilla para saber cuanto cobras, cuanto pagas, quien te debe, a quien le debes, que tienes pendiente por fecha y como se mueve realmente tu dinero.

Mensaje comercial corto:

> Controla ingresos, gastos, deudas, abonos, ahorro, agenda y estados de cuenta sin complicarte con sistemas contables.

Mensaje de privacidad:

> Tus datos son tuyos: CDB funciona localmente y te permite moverlos con un respaldo protegido.

## 14. Conclusión

CDB tiene una base funcional sólida para usuarios que necesitan controlar dinero, deudas, pagos, cobros, ahorro y reportes sin usar herramientas contables complejas.

Su mayor fortaleza comercial esta en convertir registros cotidianos en claridad operativa:

- Que entro.
- Que salió.
- Que falta por cobrar.
- Que falta por pagar.
- Que vence en el periodo.
- Que eventos, notas y tareas tiene cada día.
- Cual es la utilidad mensual.
- Como respaldar la información.

Para un análisis comercial, CDB tiene potencial en microemprendimiento, autoempleo, finanzas personales y negocios pequeños que operan con crédito, parcialidades, cobranza informal o actividades diarias que necesitan organización por calendario.
