import 'package:ecotrack_rutasegura/domain/entidades/lectura_aceleracion.dart';
import 'package:ecotrack_rutasegura/domain/entidades/reporte.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/alerta_impacto_controller.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/formulario_reporte_controller.dart';
import 'package:ecotrack_rutasegura/presentation/controllers/reportes_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../soporte/dobles_de_prueba.dart';

void main() {
  group('ReportesController', () {
    late RepositorioReportesEnMemoria repositorio;
    late NotificacionesEspia notificaciones;
    late ConectividadSimulada conectividad;
    late ReportesController controlador;

    setUp(() {
      repositorio = RepositorioReportesEnMemoria();
      notificaciones = NotificacionesEspia();
      conectividad = ConectividadSimulada(conectado: false);
      controlador = ReportesController(
        repositorio: repositorio,
        notificaciones: notificaciones,
        conectividad: conectividad,
      );
    });

    tearDown(() async {
      controlador.dispose();
      await conectividad.cerrar();
    });

    test('registrar sin señal guarda localmente, notifica a la vista y avisa al operador',
        () async {
      // Arrange
      await controlador.iniciar();
      var avisosALaVista = 0;
      controlador.addListener(() => avisosALaVista++);

      // Act
      final resultado = await controlador.registrarReporte(
        codigo: 'eco-2048-mx',
        tipo: TipoReporte.entrega,
        descripcion: 'Entrega de composta en bodega norte',
        prioridad: 3,
      );

      // Assert
      expect(resultado.exito, isTrue);
      expect(controlador.totalReportes, 1);
      expect(controlador.pendientes, 1);
      expect(controlador.reportes.first.codigo, 'ECO-2048-MX');
      expect(avisosALaVista, greaterThan(0));
      expect(notificaciones.titulos, hasLength(1));
    });

    test('rechaza un código duplicado', () async {
      // Arrange
      await controlador.registrarReporte(
        codigo: 'ECO-1111-AA',
        tipo: TipoReporte.incidencia,
        descripcion: 'Llanta ponchada en carretera federal',
        prioridad: 3,
      );

      // Act
      final duplicado = await controlador.registrarReporte(
        codigo: 'ECO-1111-AA',
        tipo: TipoReporte.incidencia,
        descripcion: 'Otro reporte con el mismo código',
        prioridad: 2,
      );

      // Assert
      expect(duplicado.exito, isFalse);
      expect(repositorio.almacen, hasLength(1));
    });

    test('al recuperar la señal sincroniza automáticamente los pendientes', () async {
      // Arrange
      await controlador.iniciar();
      await controlador.registrarReporte(
        codigo: 'ECO-3333-CC',
        tipo: TipoReporte.recoleccion,
        descripcion: 'Recolección de cartón en sucursal centro',
        prioridad: 2,
      );
      expect(controlador.pendientes, 1);

      // Act
      conectividad.cambiar(true);
      await pumpEventQueue();

      // Assert
      expect(controlador.hayConexion, isTrue);
      expect(controlador.pendientes, 0);
      expect(notificaciones.titulos.last, 'Envío confirmado');
    });
  });

  group('AlertaImpactoController', () {
    late AlertaSonoraEspia audio;
    late NotificacionesEspia notificaciones;
    late AlertaImpactoController controlador;

    setUp(() {
      audio = AlertaSonoraEspia();
      notificaciones = NotificacionesEspia();
      controlador = AlertaImpactoController(
        alertaSonora: audio,
        notificaciones: notificaciones,
        enfriamiento: const Duration(seconds: 5),
      );
    });

    test('ignora lecturas normales y dispara alerta, sonido y notificación sobre el umbral', () {
      // Arrange
      final normal = LecturaAceleracion(x: 1, y: 2, z: 9.8);
      final impacto = LecturaAceleracion(x: 0.5, y: 22.3, z: 9.8);

      // Act
      controlador.procesarLectura(normal);
      final alertaTrasLecturaNormal = controlador.alertaActiva;
      controlador.procesarLectura(impacto);

      // Assert
      expect(alertaTrasLecturaNormal, isFalse);
      expect(controlador.alertaActiva, isTrue);
      expect(controlador.impactosDetectados, 1);
      expect(audio.reproducciones, 1);
      expect(notificaciones.titulos, hasLength(1));
      expect(controlador.lecturaActual.value, same(impacto));

      controlador.dispose();
    });

    test('el enfriamiento evita alarmas repetidas y dispose libera el audio', () {
      // Arrange
      controlador.simularImpacto();

      // Act
      controlador.simularImpacto();
      controlador.simularImpacto();
      controlador.dispose();

      // Assert
      expect(controlador.impactosDetectados, 1);
      expect(controlador.alertasOmitidas, 2);
      expect(audio.reproducciones, 1);
      expect(audio.liberado, isTrue);
    });
  });

  group('FormularioReporteController', () {
    test('valida con RegExp y solo habilita el envío al aceptar términos', () {
      // Arrange
      final reportes = ReportesController(
        repositorio: RepositorioReportesEnMemoria(),
        notificaciones: NotificacionesEspia(),
        conectividad: ConectividadSimulada(),
      );
      final formulario = FormularioReporteController(reportes: reportes);

      // Act
      final errorFormato = formulario.validarCodigo('ECO-12-X');
      final sinError = formulario.validarCodigo('eco-1234-ab');
      final antesDeAceptar = formulario.puedeEnviar;
      formulario.alternarTerminos(true);

      // Assert
      expect(errorFormato, isNotNull);
      expect(sinError, isNull);
      expect(antesDeAceptar, isFalse);
      expect(formulario.puedeEnviar, isTrue);
      expect(formulario.validarCodigo(formulario.sugerirCodigo()), isNull);

      formulario.dispose();
      reportes.dispose();
    });
  });
}
