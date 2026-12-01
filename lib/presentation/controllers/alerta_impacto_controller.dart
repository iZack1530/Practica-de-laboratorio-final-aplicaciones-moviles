import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/contratos/servicio_alerta_sonora.dart';
import '../../domain/contratos/servicio_notificaciones.dart';
import '../../domain/entidades/lectura_aceleracion.dart';

/// Lógica del modo "Alerta de Impacto o Emergencia en Ruta".
///
/// Hay dos fuentes observables separadas para aislar el repintado:
/// * [lecturaActual] cambia ~15 veces por segundo y solo repinta el panel X/Y/Z.
/// * El propio controlador (`notifyListeners`) solo avisa cuando cambia el
///   estado de la alerta, así la tarjeta principal no se redibuja en cada muestra.
class AlertaImpactoController extends ChangeNotifier {
  AlertaImpactoController({
    required ServicioAlertaSonora alertaSonora,
    required ServicioNotificaciones notificaciones,
    this.enfriamiento = const Duration(seconds: 5),
  })  : _alertaSonora = alertaSonora,
        _notificaciones = notificaciones;

  final ServicioAlertaSonora _alertaSonora;
  final ServicioNotificaciones _notificaciones;

  /// Tiempo mínimo entre dos alarmas consecutivas (cooldown).
  final Duration enfriamiento;

  final ValueNotifier<LecturaAceleracion?> lecturaActual =
      ValueNotifier<LecturaAceleracion?>(null);

  bool _alertaActiva = false;
  bool _enEnfriamiento = false;
  int _impactosDetectados = 0;
  int _alertasOmitidas = 0;
  LecturaAceleracion? _ultimoImpacto;
  String? _errorDispositivo;
  Timer? _temporizadorEnfriamiento;
  bool _liberado = false;

  bool get alertaActiva => _alertaActiva;
  bool get enEnfriamiento => _enEnfriamiento;
  int get impactosDetectados => _impactosDetectados;
  int get alertasOmitidas => _alertasOmitidas;
  LecturaAceleracion? get ultimoImpacto => _ultimoImpacto;
  String? get errorDispositivo => _errorDispositivo;
  double get umbral => LecturaAceleracion.umbralImpacto;

  /// Recibe cada evento del Stream del acelerómetro.
  void procesarLectura(LecturaAceleracion lectura) {
    if (_liberado) return;
    lecturaActual.value = lectura;
    if (lectura.superaUmbral) _dispararAlerta(lectura);
  }

  /// Botón de simulación manual (útil en emulador o durante la defensa).
  void simularImpacto() => procesarLectura(LecturaAceleracion(x: 18.6, y: 4.2, z: 9.8));

  void descartarAlerta() {
    if (!_alertaActiva) return;
    _alertaActiva = false;
    _notificar();
  }

  void registrarErrorSensor(Object error) {
    _errorDispositivo = 'No se pudo leer el acelerómetro: $error';
    _notificar();
  }

  void _dispararAlerta(LecturaAceleracion lectura) {
    if (_enEnfriamiento) {
      _alertasOmitidas++;
      return;
    }
    _alertaActiva = true;
    _enEnfriamiento = true;
    _impactosDetectados++;
    _ultimoImpacto = lectura;
    _temporizadorEnfriamiento?.cancel();
    _temporizadorEnfriamiento = Timer(enfriamiento, _terminarEnfriamiento);
    _notificar();

    unawaited(_ejecutarSeguro(_alertaSonora.reproducirAlerta));
    unawaited(
      _ejecutarSeguro(
        () => _notificaciones.mostrarAltaPrioridad(
          titulo: '⚠️ Impacto detectado en ruta',
          cuerpo: 'Eje ${lectura.ejeDominante}: '
              '${lectura.magnitudMaxima.toStringAsFixed(1)} m/s². '
              'Verifica el estado del operador y la carga.',
        ),
      ),
    );
  }

  void _terminarEnfriamiento() {
    _enEnfriamiento = false;
    _notificar();
  }

  Future<void> _ejecutarSeguro(Future<void> Function() accion) async {
    try {
      await accion();
    } catch (error) {
      _errorDispositivo = 'Error de dispositivo: $error';
      _notificar();
    }
  }

  void _notificar() {
    if (!_liberado) notifyListeners();
  }

  /// Prevención de fugas de memoria: cancela el temporizador, libera el
  /// ValueNotifier y el reproductor de audio nativo.
  @override
  void dispose() {
    _liberado = true;
    _temporizadorEnfriamiento?.cancel();
    lecturaActual.dispose();
    unawaited(_alertaSonora.liberar());
    super.dispose();
  }
}
