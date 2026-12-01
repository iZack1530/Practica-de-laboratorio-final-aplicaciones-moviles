/// Tipos de reporte que un operador puede levantar en campo.
enum TipoReporte {
  entrega('Entrega'),
  recoleccion('Recolección'),
  incidencia('Incidencia'),
  emergencia('Emergencia');

  const TipoReporte(this.etiqueta);

  /// Texto legible para la interfaz.
  final String etiqueta;

  /// Reconstruye el tipo a partir del nombre persistido en SQLite.
  static TipoReporte desdeNombre(String nombre) => TipoReporte.values.firstWhere(
        (tipo) => tipo.name == nombre,
        orElse: () => TipoReporte.incidencia,
      );
}

/// Entidad inmutable del negocio: un reporte o pedido levantado en ruta.
///
/// Todas las propiedades son privadas (`_`) y se exponen mediante getters.
/// Las reglas del negocio se verifican en tiempo de desarrollo con `assert`
/// dentro de la lista de inicialización.
class Reporte {
  Reporte({
    int? id,
    required String codigo,
    required TipoReporte tipo,
    required String descripcion,
    required int prioridad,
    required DateTime fechaCreacion,
    bool sincronizado = false,
    int? idRemoto,
  })  : assert(
          patronCodigo.hasMatch(codigo),
          'El código "$codigo" no cumple el formato ECO-0000-AA',
        ),
        assert(
          descripcion.trim().length >= longitudMinimaDescripcion,
          'La descripción debe tener al menos $longitudMinimaDescripcion caracteres',
        ),
        assert(
          prioridad >= prioridadMinima && prioridad <= prioridadMaxima,
          'La prioridad debe estar entre $prioridadMinima y $prioridadMaxima',
        ),
        assert(
          !sincronizado || idRemoto != null,
          'Un reporte sincronizado debe tener identificador remoto',
        ),
        _id = id,
        _codigo = codigo,
        _tipo = tipo,
        _descripcion = descripcion,
        _prioridad = prioridad,
        _fechaCreacion = fechaCreacion,
        _sincronizado = sincronizado,
        _idRemoto = idRemoto;

  /// Código de identificación oficial: ECO-0000-AA (ej. ECO-2048-MX).
  static final RegExp patronCodigo = RegExp(r'^ECO-\d{4}-[A-Z]{2}$');
  static const int prioridadMinima = 1;
  static const int prioridadMaxima = 5;
  static const int longitudMinimaDescripcion = 10;
  static const int longitudMaximaDescripcion = 280;

  final int? _id;
  final String _codigo;
  final TipoReporte _tipo;
  final String _descripcion;
  final int _prioridad;
  final DateTime _fechaCreacion;
  final bool _sincronizado;
  final int? _idRemoto;

  int? get id => _id;
  String get codigo => _codigo;
  TipoReporte get tipo => _tipo;
  String get descripcion => _descripcion;
  int get prioridad => _prioridad;
  DateTime get fechaCreacion => _fechaCreacion;
  bool get sincronizado => _sincronizado;
  int? get idRemoto => _idRemoto;

  // ---------- Getters computados ----------

  /// Un reporte es urgente si es una emergencia o su prioridad es Alta/Crítica.
  bool get esUrgente => _tipo == TipoReporte.emergencia || _prioridad >= 4;

  /// Pendiente de enviar a la nube (estrategia Offline-First).
  bool get estaPendiente => !_sincronizado;

  String get etiquetaPrioridad => etiquetaParaPrioridad(_prioridad);

  String get fechaLegible {
    String dosDigitos(int valor) => valor.toString().padLeft(2, '0');
    final fecha = _fechaCreacion;
    return '${dosDigitos(fecha.day)}/${dosDigitos(fecha.month)}/${fecha.year} '
        '${dosDigitos(fecha.hour)}:${dosDigitos(fecha.minute)}';
  }

  // ---------- Reglas del negocio ----------

  static bool esCodigoValido(String codigo) => patronCodigo.hasMatch(codigo);

  static String etiquetaParaPrioridad(int prioridad) => switch (prioridad) {
        1 => 'Muy baja',
        2 => 'Baja',
        3 => 'Media',
        4 => 'Alta',
        _ => 'Crítica',
      };

  /// Devuelve una copia inmutable marcada como enviada a la nube.
  Reporte marcarSincronizado(int idRemoto) =>
      copyWith(sincronizado: true, idRemoto: idRemoto);

  Reporte copyWith({
    int? id,
    String? codigo,
    TipoReporte? tipo,
    String? descripcion,
    int? prioridad,
    DateTime? fechaCreacion,
    bool? sincronizado,
    int? idRemoto,
  }) {
    return Reporte(
      id: id ?? _id,
      codigo: codigo ?? _codigo,
      tipo: tipo ?? _tipo,
      descripcion: descripcion ?? _descripcion,
      prioridad: prioridad ?? _prioridad,
      fechaCreacion: fechaCreacion ?? _fechaCreacion,
      sincronizado: sincronizado ?? _sincronizado,
      idRemoto: idRemoto ?? _idRemoto,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Reporte &&
          other._id == _id &&
          other._codigo == _codigo &&
          other._tipo == _tipo &&
          other._descripcion == _descripcion &&
          other._prioridad == _prioridad &&
          other._fechaCreacion == _fechaCreacion &&
          other._sincronizado == _sincronizado &&
          other._idRemoto == _idRemoto;

  @override
  int get hashCode => Object.hash(
        _id,
        _codigo,
        _tipo,
        _descripcion,
        _prioridad,
        _fechaCreacion,
        _sincronizado,
        _idRemoto,
      );

  @override
  String toString() => 'Reporte($_codigo, ${_tipo.name}, prioridad: $_prioridad, '
      'sincronizado: $_sincronizado)';
}
