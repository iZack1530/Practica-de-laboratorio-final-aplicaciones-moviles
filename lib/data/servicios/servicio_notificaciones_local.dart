import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../domain/contratos/servicio_notificaciones.dart';

/// Implementación con `flutter_local_notifications` (canal Importance.max).
class ServicioNotificacionesLocal implements ServicioNotificaciones {
  ServicioNotificacionesLocal({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String idCanal = 'ecotrack_alta_prioridad';
  static const String nombreCanal = 'Emergencias y envíos';
  static const String descripcionCanal =
      'Alertas de impacto en ruta y confirmaciones de sincronización';

  /// Ícono monocromático en android/app/src/main/res/drawable/.
  static const String iconoNotificacion = 'ic_notificacion';

  static const NotificationDetails _detallesAltaPrioridad = NotificationDetails(
    android: AndroidNotificationDetails(
      idCanal,
      nombreCanal,
      channelDescription: descripcionCanal,
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'EcoTrack',
      enableVibration: true,
      playSound: true,
    ),
  );

  final FlutterLocalNotificationsPlugin _plugin;
  bool _inicializado = false;
  int _siguienteId = DateTime.now().millisecondsSinceEpoch.remainder(100000);

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<void> inicializar() async {
    if (_inicializado) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(iconoNotificacion),
      ),
    );
    await _android?.createNotificationChannel(
      const AndroidNotificationChannel(
        idCanal,
        nombreCanal,
        description: descripcionCanal,
        importance: Importance.max,
      ),
    );
    _inicializado = true;
  }

  /// Android 13+ exige solicitar POST_NOTIFICATIONS en tiempo de ejecución.
  Future<bool> solicitarPermiso() async =>
      await _android?.requestNotificationsPermission() ?? false;

  @override
  Future<void> mostrarAltaPrioridad({
    required String titulo,
    required String cuerpo,
  }) async {
    if (!_inicializado) await inicializar();
    await _plugin.show(
      id: _siguienteId++,
      title: titulo,
      body: cuerpo,
      notificationDetails: _detallesAltaPrioridad,
    );
  }
}
