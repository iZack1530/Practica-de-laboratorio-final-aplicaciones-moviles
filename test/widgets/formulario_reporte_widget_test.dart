import 'package:ecotrack_rutasegura/presentation/controllers/reportes_controller.dart';
import 'package:ecotrack_rutasegura/presentation/views/pantallas/pantalla_formulario_reporte.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../soporte/dobles_de_prueba.dart';

void main() {
  late RepositorioReportesEnMemoria repositorio;
  late ReportesController reportes;

  setUp(() {
    repositorio = RepositorioReportesEnMemoria();
    reportes = ReportesController(
      repositorio: repositorio,
      notificaciones: NotificacionesEspia(),
      conectividad: ConectividadSimulada(),
    );
  });

  tearDown(() => reportes.dispose());

  Future<void> montarFormulario(WidgetTester tester) => tester.pumpWidget(
        MaterialApp(home: PantallaFormularioReporte(reportesController: reportes)),
      );

  FilledButton botonEnviar(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byKey(const Key('boton_enviar_reporte')));

  testWidgets('el botón Guardar está bloqueado hasta aceptar los términos de seguridad',
      (tester) async {
    // Arrange
    await montarFormulario(tester);
    expect(botonEnviar(tester).onPressed, isNull);

    // Act
    final casilla = find.byKey(const Key('casilla_terminos'));
    await tester.ensureVisible(casilla);
    await tester.tap(casilla);
    await tester.pump();

    // Assert
    expect(botonEnviar(tester).onPressed, isNotNull);
  });

  testWidgets('un código inválido muestra el error de RegExp y no guarda nada',
      (tester) async {
    // Arrange
    await montarFormulario(tester);
    await tester.enterText(find.byKey(const Key('campo_codigo')), 'ECO-12-X');
    await tester.enterText(
      find.byKey(const Key('campo_descripcion')),
      'Entrega de insumos en zona rural sin señal',
    );
    final casilla = find.byKey(const Key('casilla_terminos'));
    await tester.ensureVisible(casilla);
    await tester.tap(casilla);
    await tester.pump();

    // Act
    final boton = find.byKey(const Key('boton_enviar_reporte'));
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    await tester.pump();

    // Assert
    expect(find.text('Formato inválido. Usa ECO-0000-AA (ej. ECO-2048-MX)'), findsOneWidget);
    expect(repositorio.almacen, isEmpty);
  });

  testWidgets('un formulario válido guarda el reporte en el repositorio', (tester) async {
    // Arrange
    await montarFormulario(tester);
    await tester.enterText(find.byKey(const Key('campo_codigo')), 'eco-2048-mx');
    await tester.enterText(
      find.byKey(const Key('campo_descripcion')),
      'Entrega de composta en bodega norte',
    );
    final casilla = find.byKey(const Key('casilla_terminos'));
    await tester.ensureVisible(casilla);
    await tester.tap(casilla);
    await tester.pump();

    // Act
    final boton = find.byKey(const Key('boton_enviar_reporte'));
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    await tester.pumpAndSettle();

    // Assert
    expect(repositorio.almacen, hasLength(1));
    expect(repositorio.almacen.single.codigo, 'ECO-2048-MX');
    expect(find.textContaining('ECO-2048-MX'), findsWidgets);
  });
}
