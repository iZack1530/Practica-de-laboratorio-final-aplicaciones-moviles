import 'package:ecotrack_rutasegura/data/modelos/reporte_modelo.dart';
import 'package:ecotrack_rutasegura/domain/entidades/lectura_aceleracion.dart';
import 'package:ecotrack_rutasegura/domain/entidades/reporte.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Entidad Reporte', () {
    test('calcula getters computados de urgencia y estado pendiente', () {
      // Arrange
      final fecha = DateTime(2026, 11, 30, 9, 5);

      // Act
      final emergencia = Reporte(
        codigo: 'ECO-2048-MX',
        tipo: TipoReporte.emergencia,
        descripcion: 'Volcadura leve en km 12, carga asegurada',
        prioridad: 2,
        fechaCreacion: fecha,
      );
      final entrega = emergencia.copyWith(tipo: TipoReporte.entrega);

      // Assert
      expect(emergencia.esUrgente, isTrue);
      expect(entrega.esUrgente, isFalse);
      expect(emergencia.estaPendiente, isTrue);
      expect(emergencia.etiquetaPrioridad, 'Baja');
      expect(emergencia.fechaLegible, '30/11/2026 09:05');
    });

    test('valida el código con RegExp y rechaza formatos inválidos con assert', () {
      // Arrange
      const validos = ['ECO-0001-AB', 'ECO-9999-ZZ'];
      const invalidos = ['eco-0001-ab', 'ECO-01-AB', 'ECO-0001-A1', 'XYZ-0001-AB', ''];

      // Act & Assert
      for (final codigo in validos) {
        expect(Reporte.esCodigoValido(codigo), isTrue, reason: codigo);
      }
      for (final codigo in invalidos) {
        expect(Reporte.esCodigoValido(codigo), isFalse, reason: codigo);
      }
      expect(
        () => Reporte(
          codigo: 'MAL-CODIGO',
          tipo: TipoReporte.entrega,
          descripcion: 'Descripción suficientemente larga',
          prioridad: 3,
          fechaCreacion: DateTime(2026),
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('ReporteModelo (serialización)', () {
    test('toMap y fromMap reconstruyen el mismo reporte sin pérdida', () {
      // Arrange
      final original = ReporteModelo(
        id: 7,
        codigo: 'ECO-1234-QR',
        tipo: TipoReporte.recoleccion,
        descripcion: 'Recolección de 40 kg de PET en centro de acopio',
        prioridad: 4,
        fechaCreacion: DateTime.fromMillisecondsSinceEpoch(1764500000000),
        sincronizado: true,
        idRemoto: 252,
      );

      // Act
      final mapa = original.toMap();
      final reconstruido = ReporteModelo.fromMap(mapa);

      // Assert
      expect(mapa['tipo'], 'recoleccion');
      expect(mapa['sincronizado'], 1);
      expect(reconstruido, equals(original));
    });
  });

  group('LecturaAceleracion', () {
    test('detecta impacto cuando cualquier eje supera 15 m/s²', () {
      // Arrange
      final reposo = LecturaAceleracion(x: 0.2, y: 0.1, z: 9.81);
      final golpeLateral = LecturaAceleracion(x: -16.4, y: 2, z: 9.8);

      // Act & Assert
      expect(reposo.superaUmbral, isFalse);
      expect(golpeLateral.superaUmbral, isTrue);
      expect(golpeLateral.ejeDominante, 'X');
      expect(golpeLateral.magnitudMaxima, closeTo(16.4, 0.001));
    });
  });
}
