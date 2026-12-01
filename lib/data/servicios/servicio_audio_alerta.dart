import 'package:audioplayers/audioplayers.dart';

import '../../domain/contratos/servicio_alerta_sonora.dart';

/// Reproduce el efecto local `assets/audio/alerta_impacto.wav`.
class ServicioAudioAlerta implements ServicioAlertaSonora {
  ServicioAudioAlerta({AudioPlayer? reproductor})
      : _reproductor = reproductor ?? AudioPlayer();

  /// `AssetSource` antepone automáticamente el prefijo `assets/`.
  static const String rutaSonido = 'audio/alerta_impacto.wav';

  final AudioPlayer _reproductor;
  bool _liberado = false;

  @override
  Future<void> reproducirAlerta() async {
    if (_liberado) return;
    await _reproductor.stop();
    await _reproductor.play(AssetSource(rutaSonido), volume: 1.0);
  }

  @override
  Future<void> liberar() async {
    if (_liberado) return;
    _liberado = true;
    await _reproductor.dispose();
  }
}
