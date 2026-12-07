# Leep · app de finanzas personales para Peru

Lee los correos que tu banco te manda cada vez que gastas, los convierte en
movimientos clasificados y arma tu presupuesto solo. Todo pasa en el telefono:
no hay servidor, no hay cuenta que crear y tus datos no salen del dispositivo.

Es un port a Flutter del sistema que ya venia corriendo sobre Google Apps
Script y Sheets (`message (6).txt` y `code.html` en la carpeta de arriba). Los
parsers, el motor de reglas y la deteccion de suscripciones son portes fieles
de ese codigo, que lleva meses probado contra correos reales del BCP.

---

## Que hace

| | |
|---|---|
| **Lee tus correos** | Solo de los bancos que autorices. Permiso de lectura, nada mas. |
| **Clasifica solo** | 70 reglas de fabrica con comercios peruanos reales. Lo que corriges se vuelve regla. |
| **Detecta suscripciones** | Cargos que se repiten cada mes con el mismo monto y cerca del mismo dia. |
| **Presupuesto por categoria** | Con aviso cuando te acercas al limite. |
| **Metas de ahorro** | Ahorro con nombre. Lo que aportas sale de tu ahorro del mes, no de un presupuesto. |
| **Ingresos del regimen peruano** | Sueldo, quincena, gratificacion, CTS y el resto, a un toque desde el registro manual. |
| **Patrimonio neto** | Liquidez, deuda e inversiones, en soles y dolares. |

### Lo que es especificamente de aca

- **Plantillas del BCP.** Las nueve que manda el Servicio de Notificaciones:
  consumo con tarjeta, pago de tarjeta, transferencia entre cuentas propias,
  transferencia a terceros, Yape, retiro en cajero, transferencia desde cajero,
  devolucion y pago de servicios.
- **Yape y Plin.** Un Plin viaja por el canal de la tarjeta de debito, pero no
  es una compra: es plata que le mandas a una persona. Se registra aparte para
  que no infle el consumo de tu tarjeta.
- **Dos libros, uno por moneda.** Soles y dolares llevan cada uno sus
  movimientos y su presupuesto, y nada se convierte para sumarse: un cargo de
  $20 se queda en $20 y no aparece como S/ 75 en el total del mes. Arriba se
  cambia de libro. El tipo de cambio sigue ahi, pero solo para mostrar
  equivalencias y para el patrimonio, no para armar totales.
- **"Este dinero no es mio".** Para la cuenta del negocio de un familiar que tu
  operas: el banco te manda el correo porque tu haces la operacion, pero esa
  plata nunca fue tuya. Esos correos no se registran.
- **Solo tarjeta de credito, de fabrica.** Los consumos de debito se ignoran
  salvo que los actives. Es lo que evita contar dos veces la misma compra.
- **Zona horaria de Lima fija (UTC-5).** Peru no usa horario de verano.

---

## Como correrlo

Hace falta **Flutter 3.27 o mas nuevo**. Verificado contra Flutter 3.47.3 y
Dart 3.13.3: `flutter analyze` sin observaciones, **155 pruebas en verde** y APK
de release compilado (55.5 MB, arm64-v8a + armeabi-v7a + x86_64).

Las carpetas `android/` e `ios/` estan en `.gitignore` porque las genera la
herramienta. Si clonas el repo desde cero:

```bash
cd leep

# Genera android/, ios/, etc. Respeta lib/, test/ y pubspec.yaml.
flutter create . --project-name leep --org com.leep --platforms android,ios

flutter pub get
flutter analyze
flutter test          # la suite del parser y el clasificador
flutter run
```

La app arranca y funciona sin conectar Gmail: puedes registrar todo a mano.
Para que los gastos entren solos hay que hacer el paso de abajo.

### Si el proyecto vive dentro de OneDrive

OneDrive sincroniza y bloquea archivos mientras Gradle los esta escribiendo, y
eso rompe la compilacion de Android con errores tipo *"Could not close
incremental caches"* o *"Could not add entry to executionHistory.bin"*.

En esta maquina ya quedo resuelto asi:

- `android/gradle.properties` trae `kotlin.incremental=false`.
- `build/` y `android/.gradle/` son **uniones** (junctions) que apuntan a
  `D:\mateito-build` y `D:\mateito-gradle-state`. OneDrive no sigue los puntos
  de reparacion, asi que deja de sincronizar y de bloquear los temporales.

```powershell
mklink /J "...\mateito\build"            D:\mateito-build
mklink /J "...\mateito\android\.gradle"  D:\mateito-gradle-state
```

**Cuidado con `flutter clean`:** se lleva por delante la union de `build/`. Hay
que volver a crearla antes de compilar, o el APK sale sin `libapp.so`.

> **La trampa que cuesta encontrar.** Si borras `build/` a mano sin correr
> `flutter clean`, la cache de `.dart_tool/flutter_build/` sigue creyendo que el
> paso de AOT ya se hizo. Gradle arma el APK igual, sin `libapp.so`, y el build
> dice que todo salio bien: la app instala y se cierra al abrir. Para
> comprobarlo:
>
> ```bash
> unzip -l build/app/outputs/flutter-apk/app-release.apk | grep libapp.so
> ```
>
> Tienen que salir tres, uno por arquitectura. Si no salen, `flutter clean` y a
> compilar de nuevo.

Lo mas simple a largo plazo es mover el proyecto fuera de OneDrive.

---

## El cambio de nombre a Leep

La app se llamaba **mateito**. Al renombrarla cambio tambien el id del paquete,
de `com.mateito.mateito` a `com.leep.leep`, y eso arrastra dos consecuencias que
conviene tener presentes.

- **El cliente OAuth de Android deja de servir.** Google lo resuelve por package
  name mas SHA-1, asi que hay que crear uno nuevo en Google Cloud con
  `com.leep.leep`. Hasta entonces la sincronizacion con Gmail no conecta.
- **Los datos de una instalacion anterior no viajan.** Android le da al id nuevo
  un sandbox propio, asi que `mateito.db` se queda en el del paquete viejo.
  `BaseDatos._heredarDeMateito` mueve la base cuando las dos comparten carpeta
  (escritorio, pruebas, o una instalacion que conserve el id), pero en el
  telefono, tras el cambio de id, la instalacion arranca vacia.

## Conectar Gmail

El permiso que pide la app es `gmail.readonly`. No puede escribir, enviar ni
borrar nada, y solo mira los correos de los remitentes que tengas activos en
Ajustes.

**Tus usuarios no configuran nada de esto.** Tu creas un proyecto de Google
Cloud, y ellos solo tocan "Continuar con Google".

### 1. Proyecto y pantalla de consentimiento

1. Crea un proyecto en <https://console.cloud.google.com>.
2. Habilita la **Gmail API**.
3. En **OAuth consent screen**, tipo *External*. Agrega el scope
   `.../auth/gmail.readonly`.
4. Mientras este en *Testing*, agrega los correos de prueba en **Test users**.

### 2. Credenciales

**Android** — crea un OAuth client de tipo *Android* con tu package name
(`com.leep.leep`) y el SHA-1 de tu keystore:

```bash
# Debug
keytool -list -v -keystore ~/.android/debug.keystore \
  -alias androiddebugkey -storepass android -keypass android
```

En Android no hace falta pegar el client id en el codigo: se resuelve por
package name + SHA-1. Recuerda agregar tambien el SHA-1 de tu keystore de
release antes de publicar.

**iOS** — crea un OAuth client de tipo *iOS*, descarga el plist y agrega a
`ios/Runner/Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>com.googleusercontent.apps.TU-CLIENT-ID</string>
    </array>
  </dict>
</array>
```

Y pasa el client id en [`lib/providers.dart`](lib/providers.dart):

```dart
final autenticacionProvider = Provider<AutenticacionGmail>(
  (_) => AutenticacionGmail(clientIdIos: 'TU-CLIENT-ID.apps.googleusercontent.com'),
);
```

### 3. Antes de publicar: leelo

`gmail.readonly` es un **scope restringido**. Eso significa:

| Etapa | Que necesitas | Cuantos usuarios |
|---|---|---|
| Desarrollo y beta | Nada. Solo agregar testers en la consola | **100** |
| Publico | Verificacion de OAuth **+ evaluacion de seguridad CASA anual** (pagada) | Sin limite |

Los 100 usuarios de prueba alcanzan de sobra para validar el producto. El
salto a publico es el que hay que presupuestar: la evaluacion CASA la hace un
tercero acreditado, cuesta dinero y se renueva cada anio.

Dos cosas que ayudan a que esa revision salga bien, y que ya estan asi en el
codigo:

- La superficie de Gmail esta aislada en
  [`lib/data/gmail/`](lib/data/gmail/) y son dos endpoints. Es facil de
  auditar.
- **No se guarda ningun correo.** Se leen, se extrae el movimiento y se
  descartan. En la base solo queda el id del mensaje, que sirve para no
  registrar dos veces lo mismo.

Si mas adelante quieres etiquetar en Gmail los correos ya procesados (como
hacia la version de Apps Script), eso pide `gmail.modify`, que sube el nivel de
la evaluacion. Vale la pena pensarlo dos veces.

---

## Como esta armado

```
lib/
├── core/            texto, numeros, fechas, formato de plata, tema
├── domain/          los modelos: movimiento, cuenta, categoria, regla...
├── data/
│   ├── parser/      ★ lectura de los correos (BCP + generico)
│   ├── clasificador/★ motor de reglas, aprendizaje, suscripciones
│   ├── ingesta/     ★ la tuberia: Gmail → parser → anti duplicados → base
│   ├── gmail/       autenticacion y cliente REST
│   ├── fx/          tipo de cambio USD/PEN
│   ├── db/          esquema SQLite y catalogo de fabrica
│   └── repos/       acceso a datos y vistas para la interfaz
├── features/        las pantallas, una carpeta por seccion
└── widgets/         marca, tarjetas, fichas, dona y barras (dibujadas a mano)
```

Las tres carpetas con ★ son el corazon. Todo lo demas se puede rehacer; eso no.

**Sin generacion de codigo.** El SQL va a mano y no hay `build_runner`: se
clona, `pub get` y corre.

### Las tres capas anti duplicados

Un movimiento contado dos veces es peor que uno que falta, porque no se nota.
Por eso hay tres barreras, de la mas fuerte a la mas debil:

1. **Id del mensaje de Gmail.** Exacta, y se revisa antes de descargar nada.
2. **Banco + numero de operacion.** Atrapa el mismo aviso llegado por otro hilo.
3. **Huella** de banco, dia, importe, moneda, comercio y tarjeta. Atrapa los
   reenvios donde el banco cambia el id.

### De donde sale el saldo de una cuenta

Del saldo que escribes al crearla (el que ves ese dia en tu banco) mas todo lo
que se registra despues: los correos, lo que anotas a mano, transferencias y
pagos de tarjeta. Es la regla del prototipo v44, en `lib/domain/saldos.dart`:

- Ese saldo ya incluye todo lo anterior. Un registro anotado despues con una
  fecha anterior cuenta en su mes, pero no vuelve a mover el saldo.
- «Confirmar saldo» lo pone al dia con tu banco cuando quieras: pasa a ser el
  nuevo punto de partida.
- Una cuenta sin saldo queda como desconocida, nunca como cero, y no suma al
  patrimonio ni a «Libre para ti».
- La deuda de una tarjeta suma sus compras y resta sus pagos y devoluciones.

No es una consulta al banco: el banco no notifica todo (el sueldo, el
efectivo), y por eso esta confirmar el saldo.

---

## Las pantallas

La barra inferior sigue al prototipo v44 (`App de finanzas personales Leep/LEEP para socio (v44)`):

| En la barra | |
|---|---|
| **Inicio** | «Libre para ti», tu equilibrio entre Base, Disfrute e Impulso, lo que necesita tu atencion y tu proxima meta. |
| **Actividad** | El mes con sus flechas (hasta el primer mes con movimientos), lo que espera revision, la busqueda por comercio, categoria o monto y el panel de filtros (fecha, tipo, fuente y categoria). Marca los posibles duplicados (mismo comercio y monto en dias seguidos) sin borrar nada. Cada movimiento abre su detalle: categoria, medio de pago, pilar, origen y verificacion, con el editor a un toque. |
| **Plan** | «Este mes»: presupuesto disponible, tu equilibrio con el detalle de cada pilar (y el boton para mudar una categoria entre Base y Disfrute) y los limites por categoria. «Historial»: doce meses, los meses que se salen de la curva y cada anio. «Calendario»: los proximos 30 dias con lo que programaste (sueldo, alquiler, aportes a metas), las suscripciones y los vencimientos de tarjeta, dia por dia y con lo que te quedaria. «Asi cerraras tu mes»: el gasto estimado al cierre con su rango, el grafico dia a dia, como cerraria cada pilar, un simulador de «que pasaria si» y la explicacion de la cuenta. «Deseos» (arriba a la derecha): lo que quieres comprar, con los precios que anotas, un precio objetivo, un plan de compra, su impacto en tu presupuesto y «Ya lo compre». LEEP no consulta tiendas: los precios los anotas tu. |
| **Metas** | La principal arriba, con su camino de nenufares (un salto por cada cuarta parte), el Impulso del mes y las demas por prioridad. Se aporta de tres maneras: reservar (la plata se queda en su cuenta pero deja de estar libre), mover (una transferencia entre tus cuentas) o solo anotar. |
| **Mi dinero** | El patrimonio neto del libro (de uso inmediato, inmovilizado, inversiones, menos la deuda de tarjetas) y Cuentas, Tarjetas e Inversiones. Cada cuenta tiene su saldo y cada tarjeta su deuda, con transferir, pagar tarjeta y confirmar saldo. |

| Donde nacen | |
|---|---|
| **Del correo** (revisar) | Desde su aviso en Inicio y en Actividad. Cada movimiento dudoso con su motivo, la categoria sugerida y «Es mio, clasificalo» o «No es mio»; lo que eliges se vuelve regla. Abajo, lo que este mes ya entro solo. |
| **Insights** | Desde «Explora tu mes» en Inicio, la fila de Plan y el cajon. Avisos calculados en el telefono (limites, pilares, liquidez, suscripciones, Impulso, metas, meses atipicos), cada uno con su cuenta, sus movimientos y la opcion de descartarlo hasta que sus datos cambien. |
| **Registro manual** | Desde el boton redondo «+». En dos pasos, como el v44: cuanto, con que cuenta (o efectivo) y que dia; despues en que, con «las de siempre» a un toque. |
| **El cajon** | Desde el boton de arriba a la izquierda, como el panel de Ajustes del v44: tu perfil, apariencia e idioma, el estado del correo, las demas pantallas, «Descargar mis movimientos» (un CSV para Excel o Google Sheets, con los gastos en negativo, que se comparte desde el telefono), las monedas con el cambio de hoy y «Ver el onboarding». |
| **Mi perfil** | Nombre, nacimiento, ciudad, ingreso, hogar y que buscas con Leep, con cuanto esta respondido (de 9). Todo opcional y en el telefono. |
| **Categorias** | Los grupos con sus partes; crear un grupo o una subcategoria con emoji y color. Renombrar un grupo lleva el cambio a movimientos, reglas, limites y pilares. |
| **Suscripciones** | Lo fijo cada mes (en soles), la proxima en cobrarse, filtros y, para cada una, ver sus cobros o marcarla como que ya no va. Una se suma desde el detalle de su movimiento con «Es una suscripcion». |
| **Correo y bancos** | La conexion con Gmail, el historico, que tarjetas se registran, las transferencias a terceros, las reglas y los remitentes. |
| **Fuentes de datos** | Solo las que la app consulta de verdad (Gmail y el tipo de cambio), con su ultima lectura y el boton para actualizar el cambio. |
| **Accesibilidad** | Tamanio en tres pasos y los interruptores que la app cumple: areas de toque grandes, nombrar ingreso y gasto, animaciones. |
| **Onboarding** | La primera vez: bienvenida y tres pasos (idioma y moneda, como llegan los movimientos, el plan del mes). Ninguno obligatorio. |

### «Libre para ti» y los tres pilares

Es la formula del prototipo (`lib/domain/equilibrio.dart`): del ingreso
planificado se reserva lo mayor entre el plan y lo ya usado de Base e Impulso,
y se resta lo gastado en Disfrute. Base y Disfrute salen del gasto de cada
categoria; Impulso, de los aportes a metas e inversiones. El ingreso y el
reparto (50 · 30 · 20 de fabrica) se fijan por libro desde Inicio y se guardan
en `config`.

Y la limita por la caja: lo que hay en las cuentas de uso inmediato, mas el
ingreso programado que llega antes de fin de mes, menos la deuda de tarjetas,
lo reservado para metas y lo que falta de Base e Impulso. Manda la menor de las
dos.

## Idiomas

Castellano de fabrica e ingles desde el cajon. Los textos viven en
`lib/l10n/app_es.arb` (la plantilla) y `app_en.arb`; las traducciones salen del
diccionario del prototipo (`quipu-i18n.js`). `flutter pub get` genera las
clases: no hace falta `build_runner`. Las pantallas que aun no se pasaron al
v44 siguen con sus textos en castellano dentro del codigo.

## Dos libros, uno por moneda

Soles y dolares llevan cada uno sus movimientos, su presupuesto y sus metas.
Nada se convierte para sumarse: un cargo de $20 se queda en $20 y no aparece
como S/ 75 en el total del mes. Arriba se cambia de libro con el segmentado
`S/ | $`. El tipo de cambio sigue ahi, pero solo para mostrar equivalencias y
para el patrimonio, no para armar totales.

## Pruebas

```bash
flutter test
```

Cubren lo que de verdad se puede romper sin que nadie se de cuenta:

- **`nucleo_test.dart`** — que `"1,465"` sea mil cuatrocientos y `"12.50"` sean
  doce cincuenta; las cinco formas en que el BCP escribe una fecha; AM/PM;
  "setiembre" y "septiembre"; anios bisiestos.
- **`parser_bcp_test.dart`** — las nueve plantillas, el Plin que no se carga a
  la tarjeta, las tres politicas de transferencias a terceros, y los avisos que
  no son movimientos.
- **`clasificador_test.dart`** — que "Google Workspace" le gane al comodin
  "GOOGLE", que YouTube Premium caiga en Streaming, y que **ir al supermercado
  todos los meses no sea una suscripcion**.
- **`equilibrio_test.dart`** y **`metas_test.dart`** — «Libre para ti» con y
  sin caja, que una reserva para una meta deje de estar libre, y el proximo
  salto del camino de nenufares.
- **`actividad_test.dart`** — los filtros de Actividad, la busqueda por monto
  con punto o con coma, que una transferencia no caiga en «Sin clasificar» y
  los posibles duplicados.
- **`revision_test.dart`** — que los motivos de revision, guardados como
  texto fijo, se traduzcan sin perder la tarjeta o el nombre que llevan
  detras.
- **`cuentas_ajenas_test.dart`** — las tres direcciones del dinero ajeno, que
  la marca sobreviva a desactivar la cuenta, que un retiro en cajero no se
  confunda con un traslado, y las huellas de deduplicacion.

---

## Lo que falta

- **Sincronizacion en segundo plano.** Hoy se lee al abrir la app o al tocar
  sincronizar. Para que un cargo aparezca solo hace falta `workmanager`, o un
  backend con Gmail watch + push si algun dia quieres notificaciones al
  instante.
- **Mas bancos.** El parser generico agarra importe y comercio de cualquier
  correo y lo manda a revision. Interbank, BBVA y Scotiabank estan listados y
  apagados: para cada uno hay que escribir su plantilla, igual que la del BCP.
- **Exportar a CSV.**
- **Dividir un movimiento** ya esta en el repositorio
  (`Repositorio.dividirMovimiento`) pero todavia no tiene pantalla.
- **Ingles en todas las pantallas.** Inicio, la barra y el cajon ya estan en
  ARB. El resto se pasa a medida que cada pantalla llega al v44.
- **Las fuentes que el prototipo dibuja y no existen.** SBS, BCRP, SMV, BVL y
  el valor cuota de AFP. La pantalla de Fuentes solo lista lo que de verdad se
  consulta hoy.
