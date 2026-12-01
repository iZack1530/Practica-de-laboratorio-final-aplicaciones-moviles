import 'package:connectivity_plus/connectivity_plus.dart';

import '../../domain/contratos/monitor_conectividad.dart';

/// Detecta cambios de red con `connectivity_plus`.
class MonitorConectividadPlus implements MonitorConectividad {
  MonitorConectividadPlus({Connectivity? conectividad})
      : _conectividad = conectividad ?? Connectivity();

  final Connectivity _conectividad;

  static bool _hayRed(List<ConnectivityResult> resultados) =>
      resultados.any((resultado) => resultado != ConnectivityResult.none);

  @override
  Stream<bool> get cambios =>
      _conectividad.onConnectivityChanged.map(_hayRed).distinct();

  @override
  Future<bool> hayConexion() async =>
      _hayRed(await _conectividad.checkConnectivity());
}
