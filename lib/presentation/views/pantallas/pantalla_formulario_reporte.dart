import 'package:material_ui/material_ui.dart';

import '../../../domain/entidades/reporte.dart';
import '../../controllers/formulario_reporte_controller.dart';
import '../../controllers/reportes_controller.dart';
import '../widgets/formateador_mayusculas.dart';

/// Formulario de captura validado con `Form` + `GlobalKey<FormState>`.
class PantallaFormularioReporte extends StatefulWidget {
  const PantallaFormularioReporte({super.key, required this.reportesController});

  final ReportesController reportesController;

  @override
  State<PantallaFormularioReporte> createState() => _PantallaFormularioReporteState();
}

class _PantallaFormularioReporteState extends State<PantallaFormularioReporte> {
  final GlobalKey<FormState> _claveFormulario = GlobalKey<FormState>();
  final TextEditingController _codigo = TextEditingController();
  final TextEditingController _descripcion = TextEditingController();
  late final FormularioReporteController _formulario;

  @override
  void initState() {
    super.initState();
    _formulario = FormularioReporteController(reportes: widget.reportesController);
  }

  @override
  void dispose() {
    _codigo.dispose();
    _descripcion.dispose();
    _formulario.dispose();
    super.dispose();
  }

  void _usarCodigoSugerido() => _codigo.text = _formulario.sugerirCodigo();

  Future<void> _enviar() async {
    final formulario = _claveFormulario.currentState;
    if (formulario == null || !formulario.validate()) return;

    final resultado = await _formulario.enviar(
      codigo: _codigo.text,
      descripcion: _descripcion.text,
    );
    if (!mounted) return;

    final esquema = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(resultado.mensaje),
        backgroundColor: resultado.exito ? null : esquema.error,
      ),
    );
    if (resultado.exito) await Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo reporte de ruta')),
      body: Form(
        key: _claveFormulario,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('campo_codigo'),
              controller: _codigo,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [FormateadorMayusculas()],
              maxLength: 11,
              decoration: InputDecoration(
                labelText: 'Código de identificación',
                hintText: 'ECO-2048-MX',
                helperText: 'Formato: ECO-0000-AA',
                prefixIcon: const Icon(Icons.qr_code_2),
                suffixIcon: IconButton(
                  tooltip: 'Generar código',
                  icon: const Icon(Icons.auto_fix_high),
                  onPressed: _usarCodigoSugerido,
                ),
              ),
              validator: _formulario.validarCodigo,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TipoReporte>(
              initialValue: _formulario.tipo,
              decoration: const InputDecoration(
                labelText: 'Tipo de reporte',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: [
                for (final tipo in TipoReporte.values)
                  DropdownMenuItem(value: tipo, child: Text(tipo.etiqueta)),
              ],
              onChanged: _formulario.seleccionarTipo,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('campo_descripcion'),
              controller: _descripcion,
              minLines: 3,
              maxLines: 5,
              maxLength: Reporte.longitudMaximaDescripcion,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                hintText: 'Ej. Entrega de composta en bodega norte sin novedades',
                alignLabelWithHint: true,
              ),
              validator: _formulario.validarDescripcion,
            ),
            const SizedBox(height: 4),
            ListenableBuilder(
              listenable: _formulario,
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prioridad: ${_formulario.etiquetaPrioridad}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Slider(
                    value: _formulario.prioridad.toDouble(),
                    min: Reporte.prioridadMinima.toDouble(),
                    max: Reporte.prioridadMaxima.toDouble(),
                    divisions: Reporte.prioridadMaxima - Reporte.prioridadMinima,
                    label: _formulario.etiquetaPrioridad,
                    onChanged: _formulario.ajustarPrioridad,
                  ),
                  CheckboxListTile(
                    key: const Key('casilla_terminos'),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _formulario.aceptaTerminos,
                    onChanged: _formulario.alternarTerminos,
                    title: const Text('Acepto los protocolos de seguridad en ruta'),
                    subtitle: const Text(
                      'Confirmo que la información es verídica y que el vehículo '
                      'se encuentra detenido al capturar el reporte.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('boton_enviar_reporte'),
                      // Regla de Material 3: onPressed null = botón deshabilitado.
                      onPressed: _formulario.puedeEnviar ? _enviar : null,
                      icon: _formulario.enviando
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: const Text('Guardar reporte'),
                    ),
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
