import '../entidades/reporte.dart';

/// Contrato del dominio para los reportes de campo.
///
/// La capa de presentación solo conoce esta abstracción; la implementación
/// concreta (SQLite + API REST) vive en la capa de datos.
abstract interface class RepositorioReportes {
  /// Lee todos los reportes guardados en el dispositivo.
  Future<List<Reporte>> obtenerTodos();

  /// Persiste el reporte localmente y lo devuelve con su id asignado.
  Future<Reporte> guardar(Reporte reporte);

  /// Indica si un código de identificación ya fue registrado.
  Future<bool> existeCodigo(String codigo);

  /// Envía a la nube los reportes pendientes y devuelve cuántos se enviaron.
  Future<int> sincronizarPendientes();
}
