import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../domain/contratos/fuente_acelerometro.dart';
import '../../controllers/alerta_impacto_controller.dart';
import '../../controllers/catalogo_controller.dart';
import '../../controllers/reportes_controller.dart';
import 'pantalla_alerta.dart';
import 'pantalla_reportes.dart';
import 'pantalla_tablero.dart';

/// Contenedor con NavigationBar de Material 3.
class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({
    super.key,
    required this.reportesController,
    required this.catalogoController,
    required this.fuenteAcelerometro,
    required this.crearAlertaController,
  });

  final ReportesController reportesController;
  final CatalogoController catalogoController;
  final FuenteAcelerometro fuenteAcelerometro;
  final AlertaImpactoController Function() crearAlertaController;

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  final ValueNotifier<int> _seccion = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    // La carga de datos se dispara aquí, nunca dentro de build().
    unawaited(widget.reportesController.iniciar());
    unawaited(widget.catalogoController.cargar());
  }

  @override
  void dispose() {
    _seccion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _seccion,
      builder: (context, _) => Scaffold(
        // Al salir de la pestaña "Alerta", su State ejecuta dispose()
        // y cancela la suscripción al acelerómetro.
        body: switch (_seccion.value) {
          0 => PantallaTablero(
              catalogo: widget.catalogoController,
              reportes: widget.reportesController,
            ),
          1 => PantallaReportes(controller: widget.reportesController),
          _ => PantallaAlerta(
              fuenteAcelerometro: widget.fuenteAcelerometro,
              crearControlador: widget.crearAlertaController,
            ),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: _seccion.value,
          onDestinationSelected: (indice) => _seccion.value = indice,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Tablero',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Reportes',
            ),
            NavigationDestination(
              icon: Icon(Icons.sensors_outlined),
              selectedIcon: Icon(Icons.sensors),
              label: 'Alerta',
            ),
          ],
        ),
      ),
    );
  }
}
