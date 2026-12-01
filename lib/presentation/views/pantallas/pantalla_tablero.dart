import 'package:material_ui/material_ui.dart';

import '../../../domain/entidades/insumo.dart';
import '../../controllers/catalogo_controller.dart';
import '../../controllers/reportes_controller.dart';
import '../widgets/indicador_resumen.dart';
import '../widgets/tarjeta_insumo.dart';

/// Tablero principal: SliverAppBar colapsable + filtros con Wrap +
/// catálogo bidimensional con GridView.builder.
///
/// Vista pasiva: solo lee el estado de los controladores; cada zona dinámica
/// está envuelta en su propio `ListenableBuilder`.
class PantallaTablero extends StatelessWidget {
  const PantallaTablero({
    super.key,
    required this.catalogo,
    required this.reportes,
  });

  final CatalogoController catalogo;
  final ReportesController reportes;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: catalogo.cargar,
        child: CustomScrollView(
          // Conserva la posición de desplazamiento al cambiar de pestaña.
          key: const PageStorageKey('tablero_scroll'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              stretch: true,
              expandedHeight: 190,
              actions: [
                IconButton(
                  tooltip: 'Actualizar catálogo',
                  icon: const Icon(Icons.refresh),
                  onPressed: catalogo.cargar,
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                title: const Text('EcoTrack · RutaSegura'),
                background: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [esquema.primaryContainer, esquema.tertiaryContainer],
                    ),
                  ),
                  child: Align(
                    alignment: const Alignment(0.85, -0.1),
                    child: Icon(
                      Icons.eco_rounded,
                      size: 96,
                      color: esquema.onPrimaryContainer.withValues(alpha: 0.25),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: ListenableBuilder(
                  listenable: reportes,
                  builder: (context, _) => Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      IndicadorResumen(
                        icono: Icons.assignment_outlined,
                        titulo: 'Reportes',
                        valor: '${reportes.totalReportes}',
                      ),
                      IndicadorResumen(
                        icono: Icons.cloud_upload_outlined,
                        titulo: 'Pendientes',
                        valor: '${reportes.pendientes}',
                        resaltado: reportes.pendientes > 0,
                      ),
                      IndicadorResumen(
                        icono: reportes.hayConexion ? Icons.wifi : Icons.wifi_off,
                        titulo: 'Red',
                        valor: reportes.hayConexion ? 'En línea' : 'Sin señal',
                        resaltado: !reportes.hayConexion,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text('Catálogo de insumos ecológicos', style: tema.textTheme.titleMedium),
              ),
            ),
            SliverToBoxAdapter(
              child: ListenableBuilder(
                listenable: catalogo,
                builder: (context, _) => _BarraFiltros(catalogo: catalogo),
              ),
            ),
            SliverToBoxAdapter(
              child: ListenableBuilder(
                listenable: catalogo,
                builder: (context, _) => _CuadriculaInsumos(catalogo: catalogo),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

/// Filtros adaptativos: `Wrap` salta de línea en lugar de desbordar
/// (sin errores de RenderFlex Overflow en pantallas angostas).
class _BarraFiltros extends StatelessWidget {
  const _BarraFiltros({required this.catalogo});

  final CatalogoController catalogo;

  @override
  Widget build(BuildContext context) {
    if (catalogo.categorias.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          FilterChip(
            label: const Text('Todas'),
            selected: !catalogo.hayFiltros,
            onSelected: (_) => catalogo.limpiarFiltros(),
          ),
          for (final categoria in catalogo.categorias)
            FilterChip(
              label: Text(Insumo.legibleParaCategoria(categoria)),
              selected: catalogo.estaSeleccionada(categoria),
              onSelected: (_) => catalogo.alternarCategoria(categoria),
            ),
        ],
      ),
    );
  }
}

class _CuadriculaInsumos extends StatelessWidget {
  const _CuadriculaInsumos({required this.catalogo});

  final CatalogoController catalogo;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final aviso = catalogo.aviso;

    if (catalogo.estado == EstadoCatalogo.cargando && catalogo.insumosVisibles.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (catalogo.estado == EstadoCatalogo.error) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.cloud_off_rounded, size: 56, color: esquema.outline),
            const SizedBox(height: 12),
            Text(aviso ?? 'Error al cargar el catálogo', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.tonal(onPressed: catalogo.cargar, child: const Text('Reintentar')),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (aviso != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Card(
              color: esquema.tertiaryContainer,
              child: ListTile(
                dense: true,
                leading: Icon(Icons.offline_bolt_outlined, color: esquema.onTertiaryContainer),
                title: Text(aviso, style: TextStyle(color: esquema.onTertiaryContainer)),
              ),
            ),
          ),
        GridView.builder(
          // El GridView vive dentro de un CustomScrollView, por eso delega el
          // desplazamiento al padre y ajusta su altura a su contenido.
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            childAspectRatio: 0.68,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemCount: catalogo.insumosVisibles.length,
          itemBuilder: (context, indice) =>
              TarjetaInsumo(insumo: catalogo.insumosVisibles[indice]),
        ),
      ],
    );
  }
}
