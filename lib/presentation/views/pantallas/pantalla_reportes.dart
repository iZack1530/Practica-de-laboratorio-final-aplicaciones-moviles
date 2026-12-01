import 'package:material_ui/material_ui.dart';

import '../../controllers/reportes_controller.dart';
import '../widgets/tarjeta_reporte.dart';
import 'pantalla_formulario_reporte.dart';

/// Lista de reportes guardados en SQLite con su estado de sincronización.
class PantallaReportes extends StatelessWidget {
  const PantallaReportes({super.key, required this.controller});

  final ReportesController controller;

  Future<void> _abrirFormulario(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PantallaFormularioReporte(reportesController: controller),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes en campo'),
        actions: [
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => controller.sincronizando
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    tooltip: 'Sincronizar ahora',
                    icon: const Icon(Icons.sync),
                    onPressed: () => controller.sincronizar(),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'nuevo_reporte',
        onPressed: () => _abrirFormulario(context),
        icon: const Icon(Icons.add_task),
        label: const Text('Nuevo reporte'),
      ),
      body: RefreshIndicator(
        onRefresh: controller.cargarReportes,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final reportes = controller.reportes;
            final mensaje = controller.mensaje;
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              children: [
                if (mensaje != null)
                  Card(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    child: ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(mensaje),
                      trailing: IconButton(
                        tooltip: 'Cerrar',
                        icon: const Icon(Icons.close),
                        onPressed: controller.descartarMensaje,
                      ),
                    ),
                  ),
                if (controller.cargando && reportes.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (reportes.isEmpty)
                  const _EstadoVacio()
                else
                  for (final reporte in reportes)
                    TarjetaReporte(key: ValueKey(reporte.codigo), reporte: reporte),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EstadoVacio extends StatelessWidget {
  const _EstadoVacio();

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      child: Column(
        children: [
          Icon(Icons.assignment_add, size: 64, color: esquema.outline),
          const SizedBox(height: 12),
          const Text(
            'Aún no hay reportes.\nLos que registres se guardan en el dispositivo '
            'aunque no haya señal.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
