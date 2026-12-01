import 'package:sqflite/sqflite.dart';

import '../modelos/insumo_modelo.dart';
import 'base_datos_local.dart';
import 'esquema_bd.dart';

/// Data Access Object de la tabla `insumos` (caché offline del catálogo).
class InsumoDao {
  InsumoDao(this._baseDatos);

  final BaseDatosLocal _baseDatos;

  /// Sustituye la caché completa dentro de una transacción atómica.
  Future<void> reemplazarTodos(List<InsumoModelo> insumos) async {
    final bd = await _baseDatos.bd;
    await bd.transaction((transaccion) async {
      final lote = transaccion.batch()..delete(TablaInsumos.nombre);
      for (final insumo in insumos) {
        lote.insert(
          TablaInsumos.nombre,
          insumo.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await lote.commit(noResult: true);
    });
  }

  Future<List<InsumoModelo>> obtenerTodos() async {
    final bd = await _baseDatos.bd;
    final filas = await bd.query(
      TablaInsumos.nombre,
      columns: TablaInsumos.columnas,
      orderBy: '${TablaInsumos.categoria} ASC, ${TablaInsumos.nombreInsumo} ASC',
    );
    return filas.map(InsumoModelo.fromMap).toList();
  }

  Future<List<InsumoModelo>> obtenerPorCategoria(String categoria) async {
    final bd = await _baseDatos.bd;
    final filas = await bd.query(
      TablaInsumos.nombre,
      columns: TablaInsumos.columnas,
      where: '${TablaInsumos.categoria} = ?',
      whereArgs: [categoria],
    );
    return filas.map(InsumoModelo.fromMap).toList();
  }
}
