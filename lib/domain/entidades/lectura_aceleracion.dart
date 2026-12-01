import 'dart:math' as math;

/// Entidad inmutable: una muestra del acelerómetro en m/s².
class LecturaAceleracion {
  LecturaAceleracion({
    required double x,
    required double y,
    required double z,
    DateTime? momento,
  })  : assert(
          x.isFinite && y.isFinite && z.isFinite,
          'Las lecturas del acelerómetro deben ser números finitos',
        ),
        _x = x,
        _y = y,
        _z = z,
        _momento = momento ?? DateTime.now();

  /// Umbral de impacto/emergencia definido por la empresa (m/s²).
  static const double umbralImpacto = 15.0;

  final double _x;
  final double _y;
  final double _z;
  final DateTime _momento;

  double get x => _x;
  double get y => _y;
  double get z => _z;
  DateTime get momento => _momento;

  // ---------- Getters computados ----------

  /// Mayor valor absoluto entre los tres ejes.
  double get magnitudMaxima => math.max(_x.abs(), math.max(_y.abs(), _z.abs()));

  /// Regla del negocio: hay impacto si CUALQUIER eje supera el umbral.
  bool get superaUmbral =>
      ejeSuperaUmbral(_x) || ejeSuperaUmbral(_y) || ejeSuperaUmbral(_z);

  /// Eje con la mayor aceleración absoluta.
  String get ejeDominante {
    final maxima = magnitudMaxima;
    if (_x.abs() == maxima) return 'X';
    if (_y.abs() == maxima) return 'Y';
    return 'Z';
  }

  static bool ejeSuperaUmbral(double valor) => valor.abs() > umbralImpacto;
}
