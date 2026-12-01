/// Contrato para mostrar notificaciones locales al operador.
abstract interface class ServicioNotificaciones {
  Future<void> inicializar();

  /// Notificación de alta prioridad (banner emergente).
  Future<void> mostrarAltaPrioridad({
    required String titulo,
    required String cuerpo,
  });
}
