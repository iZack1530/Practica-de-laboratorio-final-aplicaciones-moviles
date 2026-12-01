import 'package:sensors_plus/sensors_plus.dart';

import '../../domain/contratos/fuente_acelerometro.dart';
import '../../domain/entidades/lectura_aceleracion.dart';

/// Adapta el Stream de `sensors_plus` a entidades del dominio.
class FuenteAcelerometroSensores implements FuenteAcelerometro {
  const FuenteAcelerometroSensores({
    this.periodoMuestreo = SensorInterval.uiInterval,
  });

  /// ~15 Hz: suficiente para detectar golpes sin saturar la interfaz.
  final Duration periodoMuestreo;

  @override
  Stream<LecturaAceleracion> escuchar() =>
      accelerometerEventStream(samplingPeriod: periodoMuestreo).map(
        (evento) => LecturaAceleracion(
          x: evento.x,
          y: evento.y,
          z: evento.z,
          momento: evento.timestamp,
        ),
      );
}
