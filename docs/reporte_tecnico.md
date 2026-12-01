# Reporte Técnico — EcoTrack & RutaSegura Mobile

**Materia:** Aplicaciones Móviles · **Práctica de laboratorio final**
**Integrantes:** (nombres y matrículas del equipo)
**Repositorio:** `https://github.com/<usuario>/Practica-de-laboratorio-final-aplicaciones-moviles`

## 1. Objetivo

Aplicación Flutter 3.50.1 para Android con Arquitectura Limpia por Capas y estrategia
Offline-First: los reportes de ruta se guardan en SQLite y se envían a una API REST
protegida con JWT cuando hay señal; incluye detección de impactos con el acelerómetro,
alarma sonora, notificaciones de alta prioridad y sincronización en segundo plano.

## 2. Arquitectura

Diagrama UML: ver `docs/arquitectura_uml.md` (exportar la imagen desde mermaid.live y pegarla aquí).

| Capa | Responsabilidad | Ejemplos |
|---|---|---|
| `domain` | Reglas del negocio en Dart puro | `Reporte`, `LecturaAceleracion`, contratos |
| `data` | SQLite (DAO), HTTP (JWT), plugins | `ReporteDao`, `FuenteRemotaEcoTrack` |
| `presentation` | Estado observable y vistas pasivas | `ReportesController`, `PantallaTablero` |

## 3. Decisiones técnicas

- **Offline-First:** SQLite es la fuente de verdad. `connectivity_plus` detecta el regreso de la
  señal y dispara la sincronización; Workmanager repite el proceso cada 15 min con
  `NetworkType.connected`, incluso con la app cerrada.
- **Seguridad SQL:** todas las consultas usan columnas explícitas y `whereArgs`.
- **Aislamiento gráfico:** las lecturas del acelerómetro (~15 Hz) usan un `ValueNotifier`
  separado para no redibujar la tarjeta de estado en cada muestra.
- **Fugas de memoria:** `dispose()` cancela la suscripción del sensor, el `Timer` del cooldown
  y libera el `AudioPlayer`.
- **Telemetría:** `FlutterError.onError` + `PlatformDispatcher.instance.onError` en `main.dart`.

## 4. Evidencia de pruebas

Pegar aquí la captura de la terminal de VS Code con `flutter test` mostrando **All tests passed!**
(10 pruebas unitarias + 5 de widgets).

## 5. Compilación

`flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`, instalado en el
emulador / dispositivo físico (pegar captura de la app funcionando).
