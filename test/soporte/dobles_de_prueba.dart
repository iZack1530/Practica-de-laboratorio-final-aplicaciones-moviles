import 'dart:async';

import 'package:ecotrack_rutasegura/domain/contratos/fuente_acelerometro.dart';
import 'package:ecotrack_rutasegura/domain/contratos/monitor_conectividad.dart';
import 'package:ecotrack_rutasegura/domain/contratos/servicio_alerta_sonora.dart';
import 'package:ecotrack_rutasegura/domain/contratos/servicio_notificaciones.dart';
import 'package:ecotrack_rutasegura/domain/entidades/lectura_aceleracion.dart';
import 'package:ecotrack_rutasegura/domain/entidades/reporte.dart';
import 'package:ecotrack_rutasegura/domain/repositorios/repositorio_reportes.dart';

/// Repositorio en memoria: sustituye a SQLite + HTTP en las pruebas.
class RepositorioReportesEnMemoria implements RepositorioReportes {
  final List<Reporte> almacen = [];
  int _siguienteId = 1;
  bool fallarAlSincronizar = false;

  @override
  Future<List<Reporte>> obtenerTodos() async => List.of(almacen.reversed);

  @override
  Future<Reporte> guardar(Reporte reporte) async {
    final guardado = reporte.copyWith(id: _siguienteId++);
    almacen.add(guardado);
    return guardado;
  }

  @override
  Future<bool> existeCodigo(String codigo) async =>
      almacen.any((reporte) => reporte.codigo == codigo);

  @override
  Future<int> sincronizarPendientes() async {
    if (fallarAlSincronizar) throw Exception('Sin red');
    var enviados = 0;
    for (var i = 0; i < almacen.length; i++) {
      if (almacen[i].estaPendiente) {
        almacen[i] = almacen[i].marcarSincronizado(1000 + i);
        enviados++;
      }
    }
    return enviados;
  }
}

class NotificacionesEspia implements ServicioNotificaciones {
  final List<String> titulos = [];

  @override
  Future<void> inicializar() async {}

  @override
  Future<void> mostrarAltaPrioridad({required String titulo, required String cuerpo}) async {
    titulos.add(titulo);
  }
}

class AlertaSonoraEspia implements ServicioAlertaSonora {
  int reproducciones = 0;
  bool liberado = false;

  @override
  Future<void> reproducirAlerta() async => reproducciones++;

  @override
  Future<void> liberar() async => liberado = true;
}

class ConectividadSimulada implements MonitorConectividad {
  ConectividadSimulada({this.conectado = false});

  bool conectado;
  final StreamController<bool> _cambios = StreamController<bool>.broadcast();

  void cambiar(bool valor) {
    conectado = valor;
    _cambios.add(valor);
  }

  @override
  Stream<bool> get cambios => _cambios.stream;

  @override
  Future<bool> hayConexion() async => conectado;

  Future<void> cerrar() => _cambios.close();
}

class AcelerometroSimulado implements FuenteAcelerometro {
  final StreamController<LecturaAceleracion> _flujo =
      StreamController<LecturaAceleracion>.broadcast();

  bool get tieneOyentes => _flujo.hasListener;

  void emitir(LecturaAceleracion lectura) => _flujo.add(lectura);

  @override
  Stream<LecturaAceleracion> escuchar() => _flujo.stream;

  Future<void> cerrar() => _flujo.close();
}
