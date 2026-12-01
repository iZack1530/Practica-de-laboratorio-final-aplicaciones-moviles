import 'dart:math' as math;

import '../../domain/entidades/insumo.dart';
import '../local/esquema_bd.dart';

/// Modelo de datos del catálogo con serialización para SQLite y JSON.
class InsumoModelo extends Insumo {
  InsumoModelo({
    required super.id,
    required super.nombre,
    required super.categoria,
    required super.precio,
    required super.existencias,
    required super.calificacion,
    required super.urlImagen,
  });

  /// Fila de SQLite → modelo.
  factory InsumoModelo.fromMap(Map<String, Object?> mapa) => InsumoModelo(
        id: mapa[TablaInsumos.id]! as int,
        nombre: mapa[TablaInsumos.nombreInsumo]! as String,
        categoria: mapa[TablaInsumos.categoria]! as String,
        precio: (mapa[TablaInsumos.precio]! as num).toDouble(),
        existencias: mapa[TablaInsumos.existencias]! as int,
        calificacion: (mapa[TablaInsumos.calificacion]! as num).toDouble(),
        urlImagen: mapa[TablaInsumos.urlImagen]! as String,
      );

  /// JSON de la API REST (DummyJSON /auth/products) → modelo.
  factory InsumoModelo.fromJson(Map<String, dynamic> json) => InsumoModelo(
        id: (json['id'] as num).toInt(),
        nombre: (json['title'] as String?) ?? 'Insumo sin nombre',
        categoria: (json['category'] as String?) ?? 'general',
        precio: ((json['price'] as num?) ?? 0).toDouble(),
        existencias: math.max(0, ((json['stock'] as num?) ?? 0).toInt()),
        calificacion: ((json['rating'] as num?) ?? 0).toDouble().clamp(0.0, 5.0),
        urlImagen: (json['thumbnail'] as String?) ?? '',
      );

  Map<String, Object?> toMap() => {
        TablaInsumos.id: id,
        TablaInsumos.nombreInsumo: nombre,
        TablaInsumos.categoria: categoria,
        TablaInsumos.precio: precio,
        TablaInsumos.existencias: existencias,
        TablaInsumos.calificacion: calificacion,
        TablaInsumos.urlImagen: urlImagen,
      };
}
