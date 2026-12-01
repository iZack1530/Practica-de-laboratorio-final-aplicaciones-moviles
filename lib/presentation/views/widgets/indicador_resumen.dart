import 'package:material_ui/material_ui.dart';

/// Pequeña tarjeta de métrica para el resumen del tablero.
class IndicadorResumen extends StatelessWidget {
  const IndicadorResumen({
    super.key,
    required this.icono,
    required this.titulo,
    required this.valor,
    this.resaltado = false,
  });

  final IconData icono;
  final String titulo;
  final String valor;
  final bool resaltado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final fondo = resaltado ? esquema.tertiaryContainer : esquema.surfaceContainerHigh;
    final texto = resaltado ? esquema.onTertiaryContainer : esquema.onSurface;

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 104, maxWidth: 180),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(14)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, color: texto, size: 22),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    valor,
                    style: tema.textTheme.titleMedium?.copyWith(
                      color: texto,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.labelSmall?.copyWith(color: texto),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
