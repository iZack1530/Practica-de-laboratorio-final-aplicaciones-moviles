import '../../domain/entidades/insumo.dart';
import '../../domain/repositorios/repositorio_catalogo.dart';
import '../local/insumo_dao.dart';
import '../remoto/fuente_remota_ecotrack.dart';

class RepositorioCatalogoImpl implements RepositorioCatalogo {
  RepositorioCatalogoImpl({
    required InsumoDao dao,
    required FuenteRemotaEcoTrack remoto,
  })  : _dao = dao,
        _remoto = remoto;

  final InsumoDao _dao;
  final FuenteRemotaEcoTrack _remoto;

  @override
  Future<List<Insumo>> obtenerInsumosLocales() => _dao.obtenerTodos();

  @override
  Future<List<Insumo>> actualizarDesdeRemoto() async {
    final remotos = await _remoto.descargarInsumos();
    await _dao.reemplazarTodos(remotos);
    return remotos;
  }
}
