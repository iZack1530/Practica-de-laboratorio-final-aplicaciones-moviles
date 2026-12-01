/// Contrato para detectar si el dispositivo tiene señal de red.
abstract interface class MonitorConectividad {
  /// Emite `true` cuando hay red y `false` cuando se pierde.
  Stream<bool> get cambios;

  Future<bool> hayConexion();
}
