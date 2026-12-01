import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'esquema_bd.dart';

/// Punto único de acceso al archivo embebido `ecotrack_rutasegura.db`.
class BaseDatosLocal {
  BaseDatosLocal({this.nombreArchivo = 'ecotrack_rutasegura.db'});

  static const int version = 1;

  final String nombreArchivo;

  /// Se guarda el Future (no la instancia) para que dos llamadas simultáneas
  /// no abran el archivo dos veces.
  Future<Database>? _apertura;

  Future<Database> get bd => _apertura ??= _abrir();

  Future<Database> _abrir() async {
    final directorio = await getDatabasesPath();
    return openDatabase(
      p.join(directorio, nombreArchivo),
      version: version,
      onCreate: _crearEsquema,
    );
  }

  Future<void> _crearEsquema(Database bd, int version) async {
    final lote = bd.batch()
      ..execute(TablaReportes.sqlCrear)
      ..execute(TablaReportes.sqlIndiceSincronizado)
      ..execute(TablaInsumos.sqlCrear);
    await lote.commit(noResult: true);
  }
}
