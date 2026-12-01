import 'package:ecotrack_rutasegura/domain/entidades/lectura_aceleracion.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/alerta_impacto_controller.dart';
import 'package:ecotrack_rutasegura/presentation/views/pantallas/pantalla_alerta.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../soporte/dobles_de_prueba.dart';

void main() {
  late AcelerometroSimulado acelerometro;
  late AlertaSonoraEspia audio;
  late NotificacionesEspia notificaciones;

  setUp(() {
    acelerometro = AcelerometroSimulado();
    audio = AlertaSonoraEspia();
    notificaciones = NotificacionesEspia();
  });

  tearDown(() => acelerometro.cerrar());

  Future<void> montarPantalla(WidgetTester tester) => tester.pumpWidget(
        MaterialApp(
          home: PantallaAlerta(
            fuenteAcelerometro: acelerometro,
            crearControlador: () => AlertaImpactoController(
              alertaSonora: audio,
              notificaciones: notificaciones,
              enfriamiento: const Duration(seconds: 2),
            ),
          ),
        ),
      );

  testWidgets('tocar "Simular impacto" activa la alerta visual y el sonido', (tester) async {
    // Arrange
    await montarPantalla(tester);
    expect(find.text('Monitoreo activo'), findsOneWidget);

    // Act
    await tester.tap(find.byKey(const Key('boton_simular_impacto')));
    await tester.pump();

    // Assert
    expect(find.text('¡IMPACTO DETECTADO!'), findsOneWidget);
    expect(audio.reproducciones, 1);
    expect(notificaciones.titulos, hasLength(1));

    await tester.pump(const Duration(seconds: 3)); // termina el enfriamiento
  });

  testWidgets('el Stream del acelerómetro dispara la alerta y dispose() cancela la suscripción',
      (tester) async {
    // Arrange
    await montarPantalla(tester);
    expect(acelerometro.tieneOyentes, isTrue);

    // Act
    acelerometro.emitir(LecturaAceleracion(x: 0.3, y: 0.4, z: 25.0));
    await tester.pump();

    // Assert
    expect(find.text('¡IMPACTO DETECTADO!'), findsOneWidget);
    expect(find.text('25.00'), findsOneWidget);

    // Act: se retira la pantalla del árbol → se ejecuta dispose()
    await tester.pumpWidget(const SizedBox.shrink());

    // Assert: sin fugas de memoria
    expect(acelerometro.tieneOyentes, isFalse);
    expect(audio.liberado, isTrue);
  });
}
