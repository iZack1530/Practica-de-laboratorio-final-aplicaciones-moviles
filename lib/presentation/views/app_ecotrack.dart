import 'package:material_ui/material_ui.dart';

import '../../domain/contratos/fuente_acelerometro.dart';
import '../controllers/alerta_impacto_controller.dart';
import '../controllers/catalogo_controller.dart';
import '../controllers/reportes_controller.dart';
import 'pantallas/pantalla_principal.dart';
import 'tema/tema_ecotrack.dart';

/// Raíz de la interfaz. Recibe sus dependencias ya construidas desde main.dart.
class AppEcoTrack extends StatefulWidget {
  const AppEcoTrack({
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
  State<AppEcoTrack> createState() => _AppEcoTrackState();
}

class _AppEcoTrackState extends State<AppEcoTrack> {
  @override
  void dispose() {
    widget.reportesController.dispose();
    widget.catalogoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoTrack & RutaSegura',
      debugShowCheckedModeBanner: false,
      theme: TemaEcoTrack.claro(),
      darkTheme: TemaEcoTrack.oscuro(),
      locale: const Locale('es', 'MX'),
      supportedLocales: const [Locale('es', 'MX'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: PantallaPrincipal(
        reportesController: widget.reportesController,
        catalogoController: widget.catalogoController,
        fuenteAcelerometro: widget.fuenteAcelerometro,
        crearAlertaController: widget.crearAlertaController,
      ),
    );
  }
}
