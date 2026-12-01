import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../domain/entidades/reporte.dart';
import 'reportes_controller.dart';

/// Estado y validaciones del formulario de captura de reportes.
class FormularioReporteController extends ChangeNotifier {
  FormularioReporteController({
    required ReportesController reportes,
    Random? aleatorio,
  })  : _reportes = reportes,
        _aleatorio = aleatorio ?? Random();

  final ReportesController _reportes;
  final Random _aleatorio;

  bool _aceptaTerminos = false;
  TipoReporte _tipo = TipoReporte.entrega;
  int _prioridad = 3;
  bool _enviando = false;
  bool _liberado = false;

  bool get aceptaTerminos => _aceptaTerminos;
  TipoReporte get tipo => _tipo;
  int get prioridad => _prioridad;
  bool get enviando => _enviando;
  String get etiquetaPrioridad => Reporte.etiquetaParaPrioridad(_prioridad);

  /// Material 3: el botón se bloquea (`onPressed: null`) mientras esto sea falso.
  bool get puedeEnviar => _aceptaTerminos && !_enviando;

  void alternarTerminos(bool? valor) {
    _aceptaTerminos = valor ?? false;
    _notificar();
  }

  void seleccionarTipo(TipoReporte? tipo) {
    if (tipo == null || tipo == _tipo) return;
    _tipo = tipo;
    if (tipo == TipoReporte.emergencia && _prioridad < 4) _prioridad = 5;
    _notificar();
  }

  void ajustarPrioridad(double valor) {
    final nueva = valor.round().clamp(Reporte.prioridadMinima, Reporte.prioridadMaxima);
    if (nueva == _prioridad) return;
    _prioridad = nueva;
    _notificar();
  }

  // ---------- Validaciones con RegExp ----------

  String? validarCodigo(String? valor) {
    final codigo = (valor ?? '').trim().toUpperCase();
    if (codigo.isEmpty) return 'Ingresa el código de identificación';
    if (!Reporte.esCodigoValido(codigo)) {
      return 'Formato inválido. Usa ECO-0000-AA (ej. ECO-2048-MX)';
    }
    return null;
  }

  String? validarDescripcion(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.length < Reporte.longitudMinimaDescripcion) {
      return 'Describe el reporte con al menos ${Reporte.longitudMinimaDescripcion} caracteres';
    }
    if (texto.length > Reporte.longitudMaximaDescripcion) {
      return 'Máximo ${Reporte.longitudMaximaDescripcion} caracteres';
    }
    return null;
  }

  /// Genera un código válido de ejemplo para agilizar la captura.
  String sugerirCodigo() {
    const letras = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final numero = 1000 + _aleatorio.nextInt(9000);
    final sufijo = String.fromCharCodes([
      letras.codeUnitAt(_aleatorio.nextInt(letras.length)),
      letras.codeUnitAt(_aleatorio.nextInt(letras.length)),
    ]);
    return 'ECO-$numero-$sufijo';
  }

  Future<ResultadoRegistro> enviar({
    required String codigo,
    required String descripcion,
  }) async {
    if (!puedeEnviar) {
      return ResultadoRegistro.fallido('Debes aceptar los protocolos de seguridad.');
    }
    _enviando = true;
    _notificar();
    try {
      return await _reportes.registrarReporte(
        codigo: codigo,
        tipo: _tipo,
        descripcion: descripcion,
        prioridad: _prioridad,
      );
    } finally {
      _enviando = false;
      _notificar();
    }
  }

  void _notificar() {
    if (!_liberado) notifyListeners();
  }

  @override
  void dispose() {
    _liberado = true;
    super.dispose();
  }
}
