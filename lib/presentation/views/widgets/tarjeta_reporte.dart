import 'package:material_ui/material_ui.dart';

import '../../../domain/entidades/reporte.dart';

/// Elemento de la lista de reportes con su estado de sincronización.
class TarjetaReporte extends StatelessWidget {
  const TarjetaReporte({super.key, required this.reporte});

  final Reporte reporte;

  static IconData _iconoPara(TipoReporte tipo) => switch (tipo) {
        TipoReporte.entrega => Icons.local_shipping_outlined,
        TipoReporte.recoleccion => Icons.recycling,
        TipoReporte.incidencia => Icons.report_problem_outlined,
        TipoReporte.emergencia => Icons.emergency_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final colorEstado = reporte.sincronizado ? esquema.primary : esquema.tertiary;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor:
              reporte.esUrgente ? esquema.errorContainer : esquema.primaryContainer,
          foregroundColor:
              reporte.esUrgente ? esquema.onErrorContainer : esquema.onPrimaryContainer,
          child: Icon(_iconoPara(reporte.tipo)),
        ),
        title: Text(reporte.codigo, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${reporte.tipo.etiqueta} · Prioridad ${reporte.etiquetaPrioridad}\n'
          '${reporte.descripcion}',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Icon(
              reporte.sincronizado ? Icons.cloud_done_outlined : Icons.cloud_upload_outlined,
              color: colorEstado,
            ),
            Text(
              reporte.sincronizado ? 'En la nube' : 'Pendiente',
              style: tema.textTheme.labelSmall?.copyWith(color: colorEstado),
            ),
          ],
        ),
      ),
    );
  }
}
