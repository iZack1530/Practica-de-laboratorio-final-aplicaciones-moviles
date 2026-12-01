# Diagrama de clases UML — EcoTrack & RutaSegura

GitHub dibuja este diagrama automáticamente. Para el PDF, cópialo en
[mermaid.live](https://mermaid.live) y exporta la imagen PNG/SVG.

```mermaid
classDiagram
    direction LR

    namespace domain {
        class Reporte {
            -int? _id
            -String _codigo
            -TipoReporte _tipo
            -String _descripcion
            -int _prioridad
            -DateTime _fechaCreacion
            -bool _sincronizado
            +RegExp patronCodigo$
            +bool esUrgente
            +bool estaPendiente
            +marcarSincronizado(int) Reporte
            +copyWith() Reporte
        }
        class Insumo {
            -int _id
            -String _nombre
            -String _categoria
            -double _precio
            -int _existencias
            +bool hayExistencias
            +String precioFormateado
        }
        class LecturaAceleracion {
            -double _x
            -double _y
            -double _z
            +double umbralImpacto$
            +bool superaUmbral
            +String ejeDominante
        }
        class RepositorioReportes {
            <<interface>>
            +obtenerTodos() Future~List~Reporte~~
            +guardar(Reporte) Future~Reporte~
            +existeCodigo(String) Future~bool~
            +sincronizarPendientes() Future~int~
        }
        class RepositorioCatalogo {
            <<interface>>
            +obtenerInsumosLocales()
            +actualizarDesdeRemoto()
        }
        class ServicioNotificaciones {
            <<interface>>
        }
        class ServicioAlertaSonora {
            <<interface>>
        }
        class FuenteAcelerometro {
            <<interface>>
        }
        class MonitorConectividad {
            <<interface>>
        }
    }

    namespace data {
        class ReporteModelo {
            +toMap() Map
            +fromMap(Map)$ ReporteModelo
        }
        class InsumoModelo {
            +toMap() Map
            +fromMap(Map)$ InsumoModelo
            +fromJson(Map)$ InsumoModelo
        }
        class BaseDatosLocal {
            +Future~Database~ bd
        }
        class ReporteDao {
            +insertar(ReporteModelo)
            +obtenerPorEstado(bool)
            +marcarSincronizado(int, int)
        }
        class InsumoDao
        class FuenteRemotaEcoTrack {
            -String? _token
            +autenticar() Future~String~
            +descargarInsumos()
            +enviarReporte(ReporteModelo) Future~int~
        }
        class RepositorioReportesImpl
        class RepositorioCatalogoImpl
        class ServicioNotificacionesLocal
        class ServicioAudioAlerta
        class FuenteAcelerometroSensores
        class MonitorConectividadPlus
        class ServicioSegundoPlano
    }

    namespace presentation {
        class ReportesController {
            <<ChangeNotifier>>
            +iniciar()
            +registrarReporte()
            +sincronizar()
        }
        class CatalogoController {
            <<ChangeNotifier>>
            +cargar()
            +alternarCategoria(String)
        }
        class FormularioReporteController {
            <<ChangeNotifier>>
            +bool puedeEnviar
            +validarCodigo(String?) String?
        }
        class AlertaImpactoController {
            <<ChangeNotifier>>
            +ValueNotifier lecturaActual
            +procesarLectura(LecturaAceleracion)
            +simularImpacto()
        }
        class PantallaTablero
        class PantallaReportes
        class PantallaFormularioReporte
        class PantallaAlerta
    }

    ReporteModelo --|> Reporte
    InsumoModelo --|> Insumo
    RepositorioReportesImpl ..|> RepositorioReportes
    RepositorioCatalogoImpl ..|> RepositorioCatalogo
    ServicioNotificacionesLocal ..|> ServicioNotificaciones
    ServicioAudioAlerta ..|> ServicioAlertaSonora
    FuenteAcelerometroSensores ..|> FuenteAcelerometro
    MonitorConectividadPlus ..|> MonitorConectividad

    RepositorioReportesImpl --> ReporteDao
    RepositorioReportesImpl --> FuenteRemotaEcoTrack
    RepositorioCatalogoImpl --> InsumoDao
    RepositorioCatalogoImpl --> FuenteRemotaEcoTrack
    ReporteDao --> BaseDatosLocal
    InsumoDao --> BaseDatosLocal
    ServicioSegundoPlano --> RepositorioReportesImpl

    ReportesController --> RepositorioReportes
    ReportesController --> ServicioNotificaciones
    ReportesController --> MonitorConectividad
    CatalogoController --> RepositorioCatalogo
    FormularioReporteController --> ReportesController
    AlertaImpactoController --> ServicioAlertaSonora
    AlertaImpactoController --> ServicioNotificaciones

    PantallaTablero --> CatalogoController
    PantallaTablero --> ReportesController
    PantallaReportes --> ReportesController
    PantallaFormularioReporte --> FormularioReporteController
    PantallaAlerta --> AlertaImpactoController
    PantallaAlerta --> FuenteAcelerometro
```

**Regla de dependencias:** `presentation` y `data` dependen de `domain`; `domain` no depende
de nadie. Solo `main.dart` conoce las clases concretas de `data` y las inyecta en los
controladores.
