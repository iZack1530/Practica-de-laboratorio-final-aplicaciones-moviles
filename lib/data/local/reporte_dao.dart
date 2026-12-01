import 'package:sqflite/sqflite.dart';

import '../modelos/reporte_modelo.dart';
import 'base_datos_local.dart';
import 'esquema_bd.dart';

/// Data Access Object de la tabla `reportes`.
///
/// Todas las consultas seleccionan columnas explícitas y filtran con
/// parámetros posicionales (`?` + `whereArgs`) para prevenir Inyección SQL.
class ReporteDao {
  ReporteDao(this._baseDatos);

  final BaseDatosLocal _baseDatos;

  Future<int> insertar(ReporteModelo reporte) async {
    final bd = await _baseDatos.bd;
    return bd.insert(
      TablaReportes.nombre,
      reporte.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<ReporteModelo>> obtenerTodos() async {
    final bd = await _baseDatos.bd;
    final filas = await bd.query(
      TablaReportes.nombre,
      columns: TablaReportes.columnas,
      orderBy: '${TablaReportes.fechaCreacion} DESC',
    );
    return filas.map(ReporteModelo.fromMap).toList();
  }

  Future<List<ReporteModelo>> obtenerPorEstado({required bool sincronizado}) async {
    final bd = await _baseDatos.bd;
    final filas = await bd.query(
      TablaReportes.nombre,
      columns: TablaReportes.columnas,
      where: '${TablaReportes.sincronizado} = ?',
      whereArgs: [sincronizado ? 1 : 0],
      orderBy: '${TablaReportes.fechaCreacion} ASC',
    );
    return filas.map(ReporteModelo.fromMap).toList();
  }

  Future<ReporteModelo?> buscarPorCodigo(String codigo) async {
    final bd = await _baseDatos.bd;
    final filas = await bd.query(
      TablaReportes.nombre,
      columns: TablaReportes.columnas,
      where: '${TablaReportes.codigo} = ?',
      whereArgs: [codigo],
      limit: 1,
    );
    return filas.isEmpty ? null : ReporteModelo.fromMap(filas.first);
  }

  Future<int> marcarSincronizado({required int id, required int idRemoto}) async {
    final bd = await _baseDatos.bd;
    return bd.update(
      TablaReportes.nombre,
      {TablaReportes.sincronizado: 1, TablaReportes.idRemoto: idRemoto},
      where: '${TablaReportes.id} = ?',
      whereArgs: [id],
    );
  }

  Future<int> contarPendientes() async {
    final bd = await _baseDatos.bd;
    final resultado = await bd.rawQuery(
      'SELECT COUNT(${TablaReportes.id}) AS total FROM ${TablaReportes.nombre} '
      'WHERE ${TablaReportes.sincronizado} = ?',
      [0],
    );
    return Sqflite.firstIntValue(resultado) ?? 0;
  }
}
