import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/contratos/monitor_conectividad.dart';
import '../../domain/contratos/servicio_notificaciones.dart';
import '../../domain/entidades/reporte.dart';
import '../../domain/repositorios/repositorio_reportes.dart';

/// Resultado de intentar registrar un reporte desde el formulario.
class ResultadoRegistro {
  const ResultadoRegistro._({required this.exito, required this.mensaje, this.reporte});

  factory ResultadoRegistro.exitoso(Reporte reporte, {required bool enLinea}) =>
      ResultadoRegistro._(
        exito: true,
        reporte: reporte,
        mensaje: enLinea
            ? 'Reporte ${reporte.codigo} guardado. Enviando a la nube…'
            : 'Reporte ${reporte.codigo} guardado sin señal. Se enviará al recuperar conexión.',
      );

  factory ResultadoRegistro.fallido(String mensaje) =>
      ResultadoRegistro._(exito: false, mensaje: mensaje);

  final bool exito;
  final String mensaje;
  final Reporte? reporte;
}

/// Lógica observable de los reportes de campo (Offline-First).
///
/// Flujo del dato: SQLite → DAO → Repositorio → [ReportesController]
/// → `notifyListeners()` → `ListenableBuilder` repinta solo su subárbol.
class ReportesController extends ChangeNotifier {
  ReportesController({
    required RepositorioReportes repositorio,
    required ServicioNotificaciones notificaciones,
    required MonitorConectividad conectividad,
  })  : _repositorio = repositorio,
        _notificaciones = notificaciones,
        _conectividad = conectividad;

  final RepositorioReportes _repositorio;
  final ServicioNotificaciones _notificaciones;
  final MonitorConectividad _conectividad;

  List<Reporte> _reportes = const [];
  int _pendientes = 0;
  bool _cargando = false;
  bool _sincronizando = false;
  bool _hayConexion = false;
  bool _iniciado = false;
  bool _liberado = false;
  String? _mensaje;
  StreamSubscription<bool>? _suscripcionConectividad;

  List<Reporte> get reportes => _reportes;
  int get totalReportes => _reportes.length;
  int get pendientes => _pendientes;
  bool get cargando => _cargando;
  bool get sincronizando => _sincronizando;
  bool get hayConexion => _hayConexion;
  String? get mensaje => _mensaje;

  /// Carga inicial desde SQLite y escucha de conectividad.
  Future<void> iniciar() async {
    if (_iniciado) return;
    _iniciado = true;
    await cargarReportes();
    try {
      _hayConexion = await _conectividad.hayConexion();
      _suscripcionConectividad = _conectividad.cambios.listen(_alCambiarConectividad);
    } catch (_) {
      _hayConexion = false;
    }
    _notificar();
    if (_hayConexion) await sincronizar(silencioso: true);
  }

  Future<void> cargarReportes() async {
    _cargando = true;
    _notificar();
    try {
      _asignarReportes(await _repositorio.obtenerTodos());
    } catch (error) {
      _mensaje = 'No fue posible leer la base de datos local.';
    } finally {
      _cargando = false;
      _notificar();
    }
  }

  Future<ResultadoRegistro> registrarReporte({
    required String codigo,
    required TipoReporte tipo,
    required String descripcion,
    required int prioridad,
  }) async {
    final codigoNormalizado = codigo.trim().toUpperCase();
    try {
      if (await _repositorio.existeCodigo(codigoNormalizado)) {
        return ResultadoRegistro.fallido(
          'El código $codigoNormalizado ya fue registrado en este dispositivo.',
        );
      }
      final guardado = await _repositorio.guardar(
        Reporte(
          codigo: codigoNormalizado,
          tipo: tipo,
          descripcion: descripcion.trim(),
          prioridad: prioridad,
          fechaCreacion: DateTime.now(),
        ),
      );
      _asignarReportes([guardado, ..._reportes]);
      _notificar();

      await _notificarSeguro(
        titulo: guardado.esUrgente
            ? '🚨 Reporte urgente ${guardado.codigo}'
            : 'Reporte ${guardado.codigo} registrado',
        cuerpo: _hayConexion
            ? 'Guardado en el dispositivo. Sincronizando con la nube…'
            : 'Sin señal: se enviará automáticamente al recuperar conexión.',
      );
      if (_hayConexion) unawaited(sincronizar(silencioso: true));
      return ResultadoRegistro.exitoso(guardado, enLinea: _hayConexion);
    } catch (error) {
      return ResultadoRegistro.fallido('No se pudo guardar el reporte: $error');
    }
  }

  /// Envía los pendientes a la API. Si falla, los datos siguen seguros en SQLite.
  Future<void> sincronizar({bool silencioso = false}) async {
    if (_sincronizando) return;
    _sincronizando = true;
    _notificar();
    try {
      final enviados = await _repositorio.sincronizarPendientes();
      _asignarReportes(await _repositorio.obtenerTodos());
      if (enviados > 0) {
        _mensaje = '$enviados reporte(s) sincronizados con la nube.';
        await _notificarSeguro(
          titulo: 'Envío confirmado',
          cuerpo: '$enviados reporte(s) llegaron al servidor de EcoTrack.',
        );
      } else if (!silencioso) {
        _mensaje = 'Todo está sincronizado.';
      }
    } catch (error) {
      if (!silencioso) {
        _mensaje = 'Sin conexión con el servidor. Los reportes siguen guardados localmente.';
      }
    } finally {
      _sincronizando = false;
      _notificar();
    }
  }

  void descartarMensaje() {
    _mensaje = null;
    _notificar();
  }

  Future<void> _alCambiarConectividad(bool conectado) async {
    final recuperoSenal = conectado && !_hayConexion;
    _hayConexion = conectado;
    _notificar();
    if (recuperoSenal && _pendientes > 0) await sincronizar(silencioso: true);
  }

  void _asignarReportes(List<Reporte> reportes) {
    _reportes = List.unmodifiable(reportes);
    _pendientes = _reportes.where((reporte) => reporte.estaPendiente).length;
  }

  Future<void> _notificarSeguro({required String titulo, required String cuerpo}) async {
    try {
      await _notificaciones.mostrarAltaPrioridad(titulo: titulo, cuerpo: cuerpo);
    } catch (_) {
      // Una notificación fallida nunca debe impedir guardar el reporte.
    }
  }

  void _notificar() {
    if (!_liberado) notifyListeners();
  }

  @override
  void dispose() {
    _liberado = true;
    _suscripcionConectividad?.cancel();
    super.dispose();
  }
}
