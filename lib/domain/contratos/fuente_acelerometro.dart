import '../entidades/lectura_aceleracion.dart';

/// Contrato para obtener el flujo continuo del acelerómetro.
abstract interface class FuenteAcelerometro {
  Stream<LecturaAceleracion> escuchar();
}
