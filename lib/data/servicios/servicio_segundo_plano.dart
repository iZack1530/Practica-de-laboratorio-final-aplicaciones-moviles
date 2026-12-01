import 'dart:developer' as developer;

import 'package:workmanager/workmanager.dart';

import '../local/base_datos_local.dart';
import '../local/reporte_dao.dart';
import '../remoto/fuente_remota_ecotrack.dart';
import '../repositorios/repositorio_reportes_impl.dart';
import 'servicio_notificaciones_local.dart';

const String tareaSincronizacion = 'ecotrack.sincronizacion_periodica';
const String idUnicoTareaSincronizacion = 'ecotrack-sincronizacion';

/// Punto de entrada del isolate en segundo plano.
///
/// `@pragma('vm:entry-point')` impide que el compilador AOT (modo Release)
/// elimine esta función por "no usada": Android la invoca desde código nativo
/// cuando la app está cerrada, así que Dart nunca ve una llamada directa.
@pragma('vm:entry-point')
void despachadorSegundoPlano() {
  Workmanager().executeTask((nombreTarea, datosEntrada) async {
    try {
      final repositorio = RepositorioReportesImpl(
        dao: ReporteDao(BaseDatosLocal()),
        remoto: FuenteRemotaEcoTrack(),
      );
      final enviados = await repositorio.sincronizarPendientes();
      if (enviados > 0) {
        await ServicioNotificacionesLocal().mostrarAltaPrioridad(
          titulo: 'Sincronización en segundo plano',
          cuerpo: '$enviados reporte(s) enviados a la nube automáticamente.',
        );
      }
      return true;
    } catch (error, pila) {
      developer.log(
        'La tarea $nombreTarea falló; Workmanager la reintentará',
        name: 'SegundoPlano',
        error: error,
        stackTrace: pila,
      );
      return false;
    }
  });
}

/// Registra la tarea periódica que sincroniza solo cuando hay red.
class ServicioSegundoPlano {
  const ServicioSegundoPlano();

  Future<void> registrar() async {
    await Workmanager().initialize(despachadorSegundoPlano);
    await Workmanager().registerPeriodicTask(
      idUnicoTareaSincronizacion,
      tareaSincronizacion,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  }
}
