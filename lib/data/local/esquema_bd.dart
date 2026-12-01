/// Nombres de tablas y columnas centralizados para evitar errores tipográficos
/// en las consultas SQL del patrón DAO.
abstract final class TablaReportes {
  static const String nombre = 'reportes';
  static const String id = 'id';
  static const String codigo = 'codigo';
  static const String tipo = 'tipo';
  static const String descripcion = 'descripcion';
  static const String prioridad = 'prioridad';
  static const String fechaCreacion = 'fecha_creacion';
  static const String sincronizado = 'sincronizado';
  static const String idRemoto = 'id_remoto';

  /// Columnas explícitas: nunca se usa `SELECT *`.
  static const List<String> columnas = [
    id,
    codigo,
    tipo,
    descripcion,
    prioridad,
    fechaCreacion,
    sincronizado,
    idRemoto,
  ];

  static const String sqlCrear = '''
    CREATE TABLE $nombre (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $codigo TEXT NOT NULL UNIQUE,
      $tipo TEXT NOT NULL,
      $descripcion TEXT NOT NULL,
      $prioridad INTEGER NOT NULL CHECK ($prioridad BETWEEN 1 AND 5),
      $fechaCreacion INTEGER NOT NULL,
      $sincronizado INTEGER NOT NULL DEFAULT 0,
      $idRemoto INTEGER
    )
  ''';

  static const String sqlIndiceSincronizado =
      'CREATE INDEX idx_${nombre}_$sincronizado ON $nombre ($sincronizado)';
}

abstract final class TablaInsumos {
  static const String nombre = 'insumos';
  static const String id = 'id';
  static const String nombreInsumo = 'nombre';
  static const String categoria = 'categoria';
  static const String precio = 'precio';
  static const String existencias = 'existencias';
  static const String calificacion = 'calificacion';
  static const String urlImagen = 'url_imagen';

  static const List<String> columnas = [
    id,
    nombreInsumo,
    categoria,
    precio,
    existencias,
    calificacion,
    urlImagen,
  ];

  static const String sqlCrear = '''
    CREATE TABLE $nombre (
      $id INTEGER PRIMARY KEY,
      $nombreInsumo TEXT NOT NULL,
      $categoria TEXT NOT NULL,
      $precio REAL NOT NULL,
      $existencias INTEGER NOT NULL,
      $calificacion REAL NOT NULL,
      $urlImagen TEXT NOT NULL
    )
  ''';
}
