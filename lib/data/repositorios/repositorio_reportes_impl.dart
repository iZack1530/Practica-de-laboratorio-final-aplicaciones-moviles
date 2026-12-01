import '../../domain/entidades/reporte.dart';
import '../../domain/repositorios/repositorio_reportes.dart';
import '../local/reporte_dao.dart';
import '../modelos/reporte_modelo.dart';
import '../remoto/fuente_remota_ecotrack.dart';

/// Implementación Offline-First: SQLite es la fuente de verdad y la API REST
/// recibe los reportes en cuanto hay señal.
class RepositorioReportesImpl implements RepositorioReportes {
  RepositorioReportesImpl({
    required ReporteDao dao,
    required FuenteRemotaEcoTrack remoto,
  })  : _dao = dao,
        _remoto = remoto;

  final ReporteDao _dao;
  final FuenteRemotaEcoTrack _remoto;

  @override
  Future<List<Reporte>> obtenerTodos() => _dao.obtenerTodos();

  @override
  Future<Reporte> guardar(Reporte reporte) async {
    final modelo = ReporteModelo.desdeEntidad(reporte);
    final idAsignado = await _dao.insertar(modelo);
    return modelo.copyWith(id: idAsignado);
  }

  @override
  Future<bool> existeCodigo(String codigo) async =>
      await _dao.buscarPorCodigo(codigo) != null;

  @override
  Future<int> sincronizarPendientes() async {
    final pendientes = await _dao.obtenerPorEstado(sincronizado: false);
    var enviados = 0;
    for (final reporte in pendientes) {
      // Si la red falla, la excepción se propaga y los no enviados
      // permanecen pendientes para el siguiente intento.
      final idRemoto = await _remoto.enviarReporte(reporte);
      await _dao.marcarSincronizado(id: reporte.id!, idRemoto: idRemoto);
      enviados++;
    }
    return enviados;
  }
}
