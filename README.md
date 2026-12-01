# EcoTrack & RutaSegura Mobile

Aplicación móvil Flutter (Android) para supervisores y repartidores de una empresa de
distribución ecológica. Funciona **Offline-First**: los reportes se guardan en SQLite sin
señal y se sincronizan con la nube (API REST con JWT) en cuanto el dispositivo recupera red.

| Herramienta | Versión |
|---|---|
| Flutter | 3.50.1 (Dart 3.14) |
| Android Gradle Plugin / Gradle / Kotlin | 9.3.1 / 9.5.0 / 2.4.20 |
| compileSdk / targetSdk / minSdk | 36 / 36 / 24 |
| Widgets Material | `material_ui` (paquete oficial desde Flutter 3.47) |

---

## 1. Puesta en marcha (VS Code + emulador de Android Studio)

```bash
flutter pub get
flutter analyze          # debe decir: No issues found!
flutter test             # debe decir: All tests passed!
flutter run              # con el emulador encendido
```

Recomendado: emulador con **API 33 o superior** (para ver la solicitud del permiso de
notificaciones de Android 13+) e imagen con Google APIs.

> No ejecutes `flutter create .` sobre este proyecto: crearía un `test/widget_test.dart`
> de ejemplo que no compila contra esta app.

## 2. Estructura (Arquitectura Limpia por Capas)

```
lib/
├── main.dart                     ← raíz de composición + telemetría global
├── domain/                       ← Dart puro, sin Flutter ni plugins
│   ├── entidades/                ← Reporte, Insumo, LecturaAceleracion (inmutables, assert)
│   ├── repositorios/             ← contratos RepositorioReportes / RepositorioCatalogo
│   └── contratos/                ← contratos de notificaciones, audio, sensor y red
├── data/
│   ├── modelos/                  ← ReporteModelo / InsumoModelo (toMap, fromMap, fromJson)
│   ├── local/                    ← BaseDatosLocal, ReporteDao, InsumoDao (sqflite)
│   ├── remoto/                   ← FuenteRemotaEcoTrack (http + Bearer JWT + rethrow)
│   ├── repositorios/             ← implementaciones Offline-First
│   └── servicios/                ← notificaciones, audio, acelerómetro, conectividad,
│                                    Workmanager y telemetría
└── presentation/
    ├── controllers/              ← ChangeNotifier (lógica observable)
    └── views/                    ← pantallas y widgets pasivos de Material 3
test/
├── unitarias/                    ← 10 pruebas unitarias (Arrange-Act-Assert)
├── widgets/                      ← 5 pruebas de widgets (tap + pump)
└── soporte/                      ← dobles de prueba (repositorio en memoria, espías)
```

**Regla de oro:** ningún `build()` contiene SQL, HTTP ni reglas de negocio. Las vistas solo
leen getters de los controladores; las acciones se delegan con callbacks.

## 3. Dónde se cumple cada requisito

| Requisito | Archivo |
|---|---|
| Entidades con `_privadas`, getters computados y `assert` | `lib/domain/entidades/reporte.dart`, `insumo.dart`, `lectura_aceleracion.dart` |
| Modelos `toMap` / `factory fromMap` | `lib/data/modelos/` |
| DAO, columnas explícitas y `whereArgs` | `lib/data/local/reporte_dao.dart`, `insumo_dao.dart` |
| HTTP con `Authorization: Bearer <token>` y `rethrow` | `lib/data/remoto/fuente_remota_ecotrack.dart` |
| `CustomScrollView` + `SliverAppBar` + `Wrap` + `GridView.builder` | `lib/presentation/views/pantallas/pantalla_tablero.dart` |
| `Form` + `GlobalKey<FormState>` + `RegExp` + `onPressed: null` | `pantalla_formulario_reporte.dart` + `formulario_reporte_controller.dart` |
| `ChangeNotifier` + `ListenableBuilder` | `lib/presentation/controllers/` + todas las vistas |
| Acelerómetro en `initState()`, umbral 15 m/s², `dispose()` | `pantalla_alerta.dart` + `alerta_impacto_controller.dart` |
| Audio local en `assets/audio/` con cooldown y simulación | `servicio_audio_alerta.dart`, `pubspec.yaml` |
| Notificación `Importance.max` | `servicio_notificaciones_local.dart` |
| Workmanager con `@pragma('vm:entry-point')` y `NetworkType.connected` | `servicio_segundo_plano.dart` |
| Permisos `POST_NOTIFICATIONS`, `INTERNET`, `VIBRATE` | `android/app/src/main/AndroidManifest.xml` |
| `FlutterError.onError` y `PlatformDispatcher.instance.onError` | `lib/main.dart` |
| `.gitignore` estricto (`/build`, `.dart_tool/`, `.gradle/`, `.jks`, `key.properties`) | `.gitignore` |

## 4. API REST utilizada

[DummyJSON](https://dummyjson.com) (pública y gratuita):

1. `POST /auth/login` con las credenciales de demostración `emilys / emilyspass` → devuelve un JWT (`accessToken`).
2. `GET /auth/products` con `Authorization: Bearer <token>` → catálogo de insumos (se guarda en SQLite).
3. `POST /auth/posts/add` con `Authorization: Bearer <token>` → sincroniza cada reporte pendiente.

Si el token expira (401) se re-autentica una vez. Cualquier error de red se registra y se
propaga con `rethrow`; el repositorio lo captura y la app sigue funcionando con SQLite.

## 5. Pruebas manuales en el emulador

- **Offline-First:** activa el modo avión del emulador, crea un reporte (queda "Pendiente"),
  desactiva el modo avión: se sincroniza solo y aparece la notificación "Envío confirmado".
- **Persistencia:** crea reportes, cierra la app por completo (desliza en Recientes) y vuelve a abrirla.
- **Sensor:** pestaña *Alerta* → en el emulador abre `···` (Extended controls) → *Virtual sensors*
  → mueve el dispositivo bruscamente o usa el botón **Simular impacto**.
- **Fuga de memoria:** sal de la pestaña *Alerta*; su `dispose()` cancela el Stream y libera el `AudioPlayer`.

## 6. Compilación Release firmada

**Opcional (firma propia).** Desde la carpeta `android/app/`:

```bash
keytool -genkey -v -keystore ecotrack-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias ecotrack
```

En Windows, si `keytool` no se reconoce, usa el que trae Android Studio:
`"C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"`.

Después copia `android/key.properties.ejemplo` como `android/key.properties` y escribe tus
contraseñas. Ambos archivos están excluidos de Git. Si no existe `key.properties`, el APK
Release se firma con la llave de depuración (funciona igual en el emulador).

```bash
flutter build apk --release
# Resultado: build/app/outputs/flutter-apk/app-release.apk
flutter install --release        # o: adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## 7. Guía rápida para la defensa oral

**¿Cómo viaja el dato desde SQLite hasta el `ListenableBuilder`?**
`ReporteDao.obtenerTodos()` hace `query()` con columnas explícitas → cada fila se convierte con
`ReporteModelo.fromMap` → `RepositorioReportesImpl` lo devuelve como entidad `Reporte` →
`ReportesController` lo guarda en `_reportes` y llama `notifyListeners()` → solo los
`ListenableBuilder` suscritos a ese controlador reconstruyen su subárbol.

**¿Por qué `@pragma('vm:entry-point')`?**
En modo Release el compilador AOT elimina el código que no ve invocado (tree shaking).
`despachadorSegundoPlano` solo lo llama Android desde código nativo cuando la app está
cerrada, así que sin la anotación se borraría y Workmanager fallaría.

**¿Cómo se evita una fuga de memoria en `dispose()`?**
`_PantallaAlertaState.dispose()` cancela la `StreamSubscription` del acelerómetro (el sensor
deja de enviar eventos) y llama a `AlertaImpactoController.dispose()`, que cancela el `Timer`
del cooldown, libera el `ValueNotifier` y ejecuta `AudioPlayer.dispose()` para soltar el
reproductor nativo. Los formularios liberan sus `TextEditingController`.
