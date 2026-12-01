import '../../domain/entidades/reporte.dart';
import '../local/esquema_bd.dart';

/// Modelo de datos: extiende la entidad y agrega serialización.
class ReporteModelo extends Reporte {
  ReporteModelo({
    super.id,
    required super.codigo,
    required super.tipo,
    required super.descripcion,
    required super.prioridad,
    required super.fechaCreacion,
    super.sincronizado,
    super.idRemoto,
  });

  factory ReporteModelo.desdeEntidad(Reporte reporte) => ReporteModelo(
        id: reporte.id,
        codigo: reporte.codigo,
        tipo: reporte.tipo,
        descripcion: reporte.descripcion,
        prioridad: reporte.prioridad,
        fechaCreacion: reporte.fechaCreacion,
        sincronizado: reporte.sincronizado,
        idRemoto: reporte.idRemoto,
      );

  /// Reconstruye el modelo a partir de una fila de SQLite.
  factory ReporteModelo.fromMap(Map<String, Object?> mapa) => ReporteModelo(
        id: mapa[TablaReportes.id] as int?,
        codigo: mapa[TablaReportes.codigo]! as String,
        tipo: TipoReporte.desdeNombre(mapa[TablaReportes.tipo]! as String),
        descripcion: mapa[TablaReportes.descripcion]! as String,
        prioridad: mapa[TablaReportes.prioridad]! as int,
        fechaCreacion: DateTime.fromMillisecondsSinceEpoch(
          mapa[TablaReportes.fechaCreacion]! as int,
        ),
        sincronizado: mapa[TablaReportes.sincronizado] == 1,
        idRemoto: mapa[TablaReportes.idRemoto] as int?,
      );

  /// Convierte el modelo en una fila de SQLite (booleanos como 0/1).
  Map<String, Object?> toMap() => {
        if (id != null) TablaReportes.id: id,
        TablaReportes.codigo: codigo,
        TablaReportes.tipo: tipo.name,
        TablaReportes.descripcion: descripcion,
        TablaReportes.prioridad: prioridad,
        TablaReportes.fechaCreacion: fechaCreacion.millisecondsSinceEpoch,
        TablaReportes.sincronizado: sincronizado ? 1 : 0,
        TablaReportes.idRemoto: idRemoto,
      };

  /// Cuerpo JSON que se envía a la API REST al sincronizar.
  Map<String, Object> aJsonRemoto() => {
        'title': '$codigo · ${tipo.etiqueta} · prioridad $prioridad',
        'body': descripcion,
        'userId': 1,
        'tags': [tipo.name, if (esUrgente) 'urgente'],
      };
}
