import '../entidades/insumo.dart';

/// Contrato del dominio para el catálogo de insumos.
abstract interface class RepositorioCatalogo {
  /// Copia guardada en SQLite (disponible sin señal).
  Future<List<Insumo>> obtenerInsumosLocales();

  /// Descarga el catálogo desde la API REST y actualiza la copia local.
  Future<List<Insumo>> actualizarDesdeRemoto();
}
