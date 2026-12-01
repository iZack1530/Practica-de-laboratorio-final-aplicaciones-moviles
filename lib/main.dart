import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'data/local/base_datos_local.dart';
import 'data/local/insumo_dao.dart';
import 'data/local/reporte_dao.dart';
import 'data/remoto/fuente_remota_ecotrack.dart';
import 'data/repositorios/repositorio_catalogo_impl.dart';
import 'data/repositorios/repositorio_reportes_impl.dart';
import 'data/servicios/fuente_acelerometro_sensores.dart';
import 'data/servicios/monitor_conectividad_plus.dart';
import 'data/servicios/servicio_audio_alerta.dart';
import 'data/servicios/servicio_notificaciones_local.dart';
import 'data/servicios/servicio_segundo_plano.dart';
import 'data/servicios/servicio_telemetria.dart';
import 'presentation/controllers/alerta_impacto_controller.dart';
import 'presentation/controllers/catalogo_controller.dart';
import 'presentation/controllers/reportes_controller.dart';
import 'presentation/views/app_ecotrack.dart';

/// Raíz de composición: el único lugar donde se conectan las tres capas.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configurarTelemetriaGlobal();

  // ---------- Capa de datos ----------
  final baseDatos = BaseDatosLocal();
  final fuenteRemota = FuenteRemotaEcoTrack();
  final notificaciones = ServicioNotificacionesLocal();

  try {
    await notificaciones.inicializar();
  } catch (error, pila) {
    ServicioTelemetria.registrar(error, pila, origen: 'Notificaciones');
  }

  try {
    await const ServicioSegundoPlano().registrar();
  } catch (error, pila) {
    ServicioTelemetria.registrar(error, pila, origen: 'Workmanager');
  }

  // ---------- Capa de presentación ----------
  final reportesController = ReportesController(
    repositorio: RepositorioReportesImpl(dao: ReporteDao(baseDatos), remoto: fuenteRemota),
    notificaciones: notificaciones,
    conectividad: MonitorConectividadPlus(),
  );
  final catalogoController = CatalogoController(
    repositorio: RepositorioCatalogoImpl(dao: InsumoDao(baseDatos), remoto: fuenteRemota),
  );

  runApp(
    AppEcoTrack(
      reportesController: reportesController,
      catalogoController: catalogoController,
      fuenteAcelerometro: const FuenteAcelerometroSensores(),
      crearAlertaController: () => AlertaImpactoController(
        alertaSonora: ServicioAudioAlerta(),
        notificaciones: notificaciones,
      ),
    ),
  );

  // Android 13+: se pide POST_NOTIFICATIONS ya con la interfaz visible.
  unawaited(
    notificaciones.solicitarPermiso().catchError((Object error) {
      ServicioTelemetria.registrar(error, StackTrace.current, origen: 'Permisos');
      return false;
    }),
  );
}

/// Telemetría de errores:
/// * `FlutterError.onError` captura errores del framework (build, layout, paint).
/// * `PlatformDispatcher.instance.onError` captura errores asíncronos no
///   manejados fuera del framework (Futures, Streams, canales de plataforma).
void configurarTelemetriaGlobal() {
  FlutterError.onError = (FlutterErrorDetails detalles) {
    FlutterError.presentError(detalles);
    ServicioTelemetria.registrar(
      detalles.exception,
      detalles.stack,
      origen: 'FlutterError.onError',
      fatal: !detalles.silent,
    );
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace pila) {
    ServicioTelemetria.registrar(
      error,
      pila,
      origen: 'PlatformDispatcher.onError',
      fatal: true,
    );
    return true; // Error manejado: la app no se cierra.
  };
}
