import 'package:flutter/foundation.dart';

import '../../domain/entidades/insumo.dart';
import '../../domain/repositorios/repositorio_catalogo.dart';

enum EstadoCatalogo { inicial, cargando, listo, error }

/// Lógica observable del tablero de insumos.
class CatalogoController extends ChangeNotifier {
  CatalogoController({required RepositorioCatalogo repositorio})
      : _repositorio = repositorio;

  final RepositorioCatalogo _repositorio;

  List<Insumo> _insumos = const [];
  List<Insumo> _insumosVisibles = const [];
  List<String> _categorias = const [];
  final Set<String> _categoriasSeleccionadas = {};
  EstadoCatalogo _estado = EstadoCatalogo.inicial;
  bool _desdeCache = false;
  String? _aviso;
  bool _liberado = false;

  List<Insumo> get insumosVisibles => _insumosVisibles;
  List<String> get categorias => _categorias;
  EstadoCatalogo get estado => _estado;
  bool get desdeCache => _desdeCache;
  String? get aviso => _aviso;
  bool get hayFiltros => _categoriasSeleccionadas.isNotEmpty;
  int get totalInsumos => _insumos.length;

  bool estaSeleccionada(String categoria) =>
      _categoriasSeleccionadas.contains(categoria);

  /// Offline-First: primero pinta la caché de SQLite y luego intenta
  /// refrescar desde la API REST.
  Future<void> cargar() async {
    if (_estado == EstadoCatalogo.cargando) return;
    _estado = EstadoCatalogo.cargando;
    _notificar();

    try {
      final locales = await _repositorio.obtenerInsumosLocales();
      if (locales.isNotEmpty) {
        _aplicarInsumos(locales, desdeCache: true);
        _notificar();
      }
    } catch (_) {
      // Sin caché disponible: se intentará la red.
    }

    try {
      final remotos = await _repositorio.actualizarDesdeRemoto();
      _aplicarInsumos(remotos, desdeCache: false);
      _aviso = null;
      _estado = EstadoCatalogo.listo;
    } catch (_) {
      _aviso = _insumos.isEmpty
          ? 'Sin conexión y sin catálogo guardado. Conéctate al menos una vez.'
          : 'Sin señal: mostrando el catálogo guardado en el dispositivo.';
      _estado = _insumos.isEmpty ? EstadoCatalogo.error : EstadoCatalogo.listo;
    }
    _notificar();
  }

  void alternarCategoria(String categoria) {
    if (!_categoriasSeleccionadas.remove(categoria)) {
      _categoriasSeleccionadas.add(categoria);
    }
    _recalcularVisibles();
    _notificar();
  }

  void limpiarFiltros() {
    if (_categoriasSeleccionadas.isEmpty) return;
    _categoriasSeleccionadas.clear();
    _recalcularVisibles();
    _notificar();
  }

  void _aplicarInsumos(List<Insumo> insumos, {required bool desdeCache}) {
    _insumos = List.unmodifiable(insumos);
    _desdeCache = desdeCache;
    _categorias = List.unmodifiable(
      (insumos.map((insumo) => insumo.categoria).toSet().toList())..sort(),
    );
    _categoriasSeleccionadas.removeWhere((categoria) => !_categorias.contains(categoria));
    _estado = EstadoCatalogo.listo;
    _recalcularVisibles();
  }

  void _recalcularVisibles() {
    _insumosVisibles = _categoriasSeleccionadas.isEmpty
        ? _insumos
        : List.unmodifiable(
            _insumos.where((insumo) => _categoriasSeleccionadas.contains(insumo.categoria)),
          );
  }

  void _notificar() {
    if (!_liberado) notifyListeners();
  }

  @override
  void dispose() {
    _liberado = true;
    super.dispose();
  }
}
