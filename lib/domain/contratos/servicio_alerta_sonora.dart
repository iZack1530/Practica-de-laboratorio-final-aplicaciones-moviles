/// Contrato para reproducir el efecto de sonido de emergencia.
abstract interface class ServicioAlertaSonora {
  Future<void> reproducirAlerta();

  /// Libera el reproductor multimedia nativo.
  Future<void> liberar();
}
