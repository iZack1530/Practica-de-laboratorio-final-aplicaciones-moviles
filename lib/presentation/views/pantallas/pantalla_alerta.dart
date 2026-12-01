import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../domain/contratos/fuente_acelerometro.dart';
import '../../../domain/entidades/lectura_aceleracion.dart';
import '../../controllers/alerta_impacto_controller.dart';

/// Modo "Alerta de Impacto o Emergencia en Ruta".
class PantallaAlerta extends StatefulWidget {
  const PantallaAlerta({
    super.key,
    required this.fuenteAcelerometro,
    required this.crearControlador,
  });

  final FuenteAcelerometro fuenteAcelerometro;

  /// Fábrica inyectada: cada vez que se abre la pantalla se crea un
  /// controlador nuevo con su propio reproductor de audio.
  final AlertaImpactoController Function() crearControlador;

  @override
  State<PantallaAlerta> createState() => _PantallaAlertaState();
}

class _PantallaAlertaState extends State<PantallaAlerta> {
  late final AlertaImpactoController _controlador;
  StreamSubscription<LecturaAceleracion>? _suscripcionAcelerometro;

  @override
  void initState() {
    super.initState();
    _controlador = widget.crearControlador();
    // Se escucha el flujo continuo (Stream) del acelerómetro desde initState.
    _suscripcionAcelerometro = widget.fuenteAcelerometro.escuchar().listen(
          _controlador.procesarLectura,
          onError: _controlador.registrarErrorSensor,
        );
  }

  @override
  void dispose() {
    // 1) Se cancela la suscripción al sensor: deja de llegar hardware al isolate.
    _suscripcionAcelerometro?.cancel();
    _suscripcionAcelerometro = null;
    // 2) El controlador cancela su temporizador y libera el AudioPlayer nativo.
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alerta de impacto en ruta')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListenableBuilder(
            listenable: _controlador,
            builder: (context, _) => _TarjetaEstado(controlador: _controlador),
          ),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: _controlador.lecturaActual,
            builder: (context, _) => _PanelLecturas(
              lectura: _controlador.lecturaActual.value,
              umbral: _controlador.umbral,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                key: const Key('boton_simular_impacto'),
                onPressed: _controlador.simularImpacto,
                icon: const Icon(Icons.vibration),
                label: const Text('Simular impacto'),
              ),
              ListenableBuilder(
                listenable: _controlador,
                builder: (context, _) => OutlinedButton.icon(
                  onPressed: _controlador.alertaActiva ? _controlador.descartarAlerta : null,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Descartar alerta'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'En el emulador: Extended controls (···) → Virtual sensors → '
            'Accelerometer, o usa el botón "Simular impacto".',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _TarjetaEstado extends StatelessWidget {
  const _TarjetaEstado({required this.controlador});

  final AlertaImpactoController controlador;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final activa = controlador.alertaActiva;
    final fondo = activa ? esquema.error : esquema.primaryContainer;
    final texto = activa ? esquema.onError : esquema.onPrimaryContainer;
    final impacto = controlador.ultimoImpacto;
    final error = controlador.errorDispositivo;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(24),
        boxShadow: activa
            ? [BoxShadow(color: esquema.error.withValues(alpha: 0.45), blurRadius: 24)]
            : const [],
      ),
      child: Column(
        children: [
          Icon(
            activa ? Icons.warning_amber_rounded : Icons.sensors,
            size: 72,
            color: texto,
          ),
          const SizedBox(height: 8),
          Text(
            activa ? '¡IMPACTO DETECTADO!' : 'Monitoreo activo',
            textAlign: TextAlign.center,
            style: tema.textTheme.headlineSmall?.copyWith(
              color: texto,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            activa && impacto != null
                ? 'Eje ${impacto.ejeDominante} · ${impacto.magnitudMaxima.toStringAsFixed(1)} m/s²'
                : 'Se alertará si algún eje supera ${controlador.umbral.toStringAsFixed(1)} m/s²',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyMedium?.copyWith(color: texto),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              Chip(
                avatar: const Icon(Icons.bolt, size: 18),
                label: Text('Impactos: ${controlador.impactosDetectados}'),
              ),
              Chip(
                avatar: Icon(
                  controlador.enEnfriamiento ? Icons.hourglass_top : Icons.notifications_active,
                  size: 18,
                ),
                label: Text(
                  controlador.enEnfriamiento
                      ? 'Enfriamiento (${controlador.enfriamiento.inSeconds} s)'
                      : 'Listo para alertar',
                ),
              ),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(error, style: TextStyle(color: texto), textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}

class _PanelLecturas extends StatelessWidget {
  const _PanelLecturas({required this.lectura, required this.umbral});

  final LecturaAceleracion? lectura;
  final double umbral;

  @override
  Widget build(BuildContext context) {
    final actual = lectura;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Acelerómetro (m/s²)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            if (actual == null)
              const Text('Esperando datos del sensor…')
            else ...[
              _BarraEje(eje: 'X', valor: actual.x, umbral: umbral),
              _BarraEje(eje: 'Y', valor: actual.y, umbral: umbral),
              _BarraEje(eje: 'Z', valor: actual.z, umbral: umbral),
            ],
          ],
        ),
      ),
    );
  }
}

class _BarraEje extends StatelessWidget {
  const _BarraEje({required this.eje, required this.valor, required this.umbral});

  final String eje;
  final double valor;
  final double umbral;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final excede = LecturaAceleracion.ejeSuperaUmbral(valor);
    final proporcion = (valor.abs() / (umbral * 1.5)).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 24, child: Text(eje, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: proporcion,
                minHeight: 12,
                color: excede ? esquema.error : esquema.primary,
                backgroundColor: esquema.surfaceContainerHighest,
              ),
            ),
          ),
          SizedBox(
            width: 64,
            child: Text(
              valor.toStringAsFixed(2),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontFeatures: const [FontFeature.tabularFigures()],
                color: excede ? esquema.error : null,
                fontWeight: excede ? FontWeight.bold : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
