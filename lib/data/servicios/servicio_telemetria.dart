import 'dart:developer' as developer;

/// Registro de un error capturado por la telemetría global.
class RegistroError {
  RegistroError({
    required this.error,
    required this.origen,
    required this.fatal,
    this.pila,
  }) : momento = DateTime.now();

  final Object error;
  final StackTrace? pila;
  final String origen;
  final bool fatal;
  final DateTime momento;
}

/// Bitácora de errores en memoria + consola de depuración (DevTools).
///
/// En producción aquí se conectaría Crashlytics o Sentry.
abstract final class ServicioTelemetria {
  static const int _capacidad = 50;
  static final List<RegistroError> _bitacora = [];

  static List<RegistroError> get bitacora => List.unmodifiable(_bitacora);

  static void registrar(
    Object error,
    StackTrace? pila, {
    required String origen,
    bool fatal = false,
  }) {
    if (_bitacora.length >= _capacidad) _bitacora.removeAt(0);
    _bitacora.add(
      RegistroError(error: error, pila: pila, origen: origen, fatal: fatal),
    );
    developer.log(
      '[${fatal ? 'FATAL' : 'ERROR'}] $origen',
      name: 'Telemetria',
      error: error,
      stackTrace: pila,
      level: fatal ? 1200 : 1000,
    );
  }
}
