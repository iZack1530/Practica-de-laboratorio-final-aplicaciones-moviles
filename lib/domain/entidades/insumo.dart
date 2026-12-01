/// Entidad inmutable: insumo del catálogo de distribución ecológica.
class Insumo {
  Insumo({
    required int id,
    required String nombre,
    required String categoria,
    required double precio,
    required int existencias,
    required double calificacion,
    required String urlImagen,
  })  : assert(id > 0, 'El identificador del insumo debe ser positivo'),
        assert(nombre.trim().isNotEmpty, 'El insumo debe tener nombre'),
        assert(precio >= 0, 'El precio no puede ser negativo'),
        assert(existencias >= 0, 'Las existencias no pueden ser negativas'),
        assert(
          calificacion >= 0 && calificacion <= 5,
          'La calificación debe estar entre 0 y 5',
        ),
        _id = id,
        _nombre = nombre,
        _categoria = categoria,
        _precio = precio,
        _existencias = existencias,
        _calificacion = calificacion,
        _urlImagen = urlImagen;

  static const int umbralExistenciasBajas = 10;

  final int _id;
  final String _nombre;
  final String _categoria;
  final double _precio;
  final int _existencias;
  final double _calificacion;
  final String _urlImagen;

  int get id => _id;
  String get nombre => _nombre;
  String get categoria => _categoria;
  double get precio => _precio;
  int get existencias => _existencias;
  double get calificacion => _calificacion;
  String get urlImagen => _urlImagen;

  // ---------- Getters computados ----------

  bool get hayExistencias => _existencias > 0;

  bool get existenciasBajas => hayExistencias && _existencias < umbralExistenciasBajas;

  bool get tieneImagen => _urlImagen.startsWith('http');

  String get precioFormateado => '\$${_precio.toStringAsFixed(2)}';

  String get calificacionFormateada => _calificacion.toStringAsFixed(1);

  String get categoriaLegible => legibleParaCategoria(_categoria);

  /// "home-decoration" → "Home decoration".
  static String legibleParaCategoria(String categoria) {
    final texto = categoria.replaceAll('-', ' ').trim();
    if (texto.isEmpty) return 'Sin categoría';
    return texto[0].toUpperCase() + texto.substring(1);
  }

  String get etiquetaExistencias {
    if (!hayExistencias) return 'Agotado';
    if (existenciasBajas) return 'Quedan $_existencias';
    return 'Existencias: $_existencias';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Insumo && other._id == _id;

  @override
  int get hashCode => _id.hashCode;
}
