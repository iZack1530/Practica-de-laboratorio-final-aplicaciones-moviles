import 'package:material_ui/material_ui.dart';

import '../../../domain/entidades/insumo.dart';

/// Celda del catálogo bidimensional (GridView).
class TarjetaInsumo extends StatelessWidget {
  const TarjetaInsumo({super.key, required this.insumo});

  final Insumo insumo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final marcador = ColoredBox(
      color: esquema.secondaryContainer,
      child: Icon(Icons.inventory_2_outlined, size: 40, color: esquema.onSecondaryContainer),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: insumo.tieneImagen
                ? Image.network(
                    insumo.urlImagen,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, pila) => marcador,
                  )
                : marcador,
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insumo.nombre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  insumo.categoriaLegible,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.labelSmall?.copyWith(color: esquema.outline),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        insumo.precioFormateado,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.titleSmall?.copyWith(
                          color: esquema.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Icon(Icons.star_rounded, size: 16, color: esquema.tertiary),
                    Text(insumo.calificacionFormateada, style: tema.textTheme.labelSmall),
                  ],
                ),
                Text(
                  insumo.etiquetaExistencias,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: insumo.existenciasBajas || !insumo.hayExistencias
                        ? esquema.error
                        : esquema.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
