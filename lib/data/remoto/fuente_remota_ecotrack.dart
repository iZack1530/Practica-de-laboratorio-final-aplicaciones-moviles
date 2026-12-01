import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import '../modelos/insumo_modelo.dart';
import '../modelos/reporte_modelo.dart';

/// Error de comunicación con la API REST.
class ExcepcionApi implements Exception {
  const ExcepcionApi(this.mensaje, {this.codigoEstado});

  final String mensaje;
  final int? codigoEstado;

  @override
  String toString() => codigoEstado == null
      ? 'ExcepcionApi: $mensaje'
      : 'ExcepcionApi($codigoEstado): $mensaje';
}

/// Fuente de datos remota (API REST pública DummyJSON con autenticación JWT).
///
/// 1. `autenticar()` obtiene un JWT en `/auth/login`.
/// 2. Cada petición protegida inyecta `Authorization: Bearer <token>`.
/// 3. Cualquier excepción de red se registra y se propaga con `rethrow`.
class FuenteRemotaEcoTrack {
  FuenteRemotaEcoTrack({
    http.Client? cliente,
    this.urlBase = 'https://dummyjson.com',
    this.tiempoLimite = const Duration(seconds: 12),
  }) : _cliente = cliente ?? http.Client();

  /// Credenciales públicas de demostración que ofrece DummyJSON.
  static const String _usuarioDemo = 'emilys';
  static const String _claveDemo = 'emilyspass';

  final http.Client _cliente;
  final String urlBase;
  final Duration tiempoLimite;
  String? _token;

  Map<String, String> _cabecerasSeguras(String token) => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  /// Solicita un JWT nuevo y lo guarda en memoria.
  Future<String> autenticar() async {
    try {
      final respuesta = await _cliente
          .post(
            Uri.parse('$urlBase/auth/login'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': _usuarioDemo,
              'password': _claveDemo,
              'expiresInMins': 30,
            }),
          )
          .timeout(tiempoLimite);
      _verificarEstado(respuesta, operacion: 'autenticación');
      final cuerpo = jsonDecode(respuesta.body) as Map<String, dynamic>;
      final token = cuerpo['accessToken'] as String?;
      if (token == null || token.isEmpty) {
        throw const ExcepcionApi('La API no devolvió un token JWT');
      }
      return _token = token;
    } catch (error, pila) {
      _registrar('Fallo de autenticación', error, pila);
      rethrow;
    }
  }

  /// Descarga el catálogo de insumos desde un endpoint protegido.
  Future<List<InsumoModelo>> descargarInsumos({int limite = 30}) async {
    try {
      final uri = Uri.parse('$urlBase/auth/products').replace(
        queryParameters: {
          'limit': '$limite',
          'select': 'title,category,price,stock,rating,thumbnail',
        },
      );
      final respuesta = await _peticionAutenticada(
        (token) => _cliente.get(uri, headers: _cabecerasSeguras(token)),
      );
      _verificarEstado(respuesta, operacion: 'descarga del catálogo');
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      final productos = (json['products'] as List<dynamic>? ?? const []);
      return productos
          .map((elemento) => InsumoModelo.fromJson(elemento as Map<String, dynamic>))
          .toList();
    } catch (error, pila) {
      _registrar('Fallo al descargar insumos', error, pila);
      rethrow;
    }
  }

  /// Envía un reporte a la nube y devuelve el id remoto asignado.
  Future<int> enviarReporte(ReporteModelo reporte) async {
    try {
      final uri = Uri.parse('$urlBase/auth/posts/add');
      final respuesta = await _peticionAutenticada(
        (token) => _cliente.post(
          uri,
          headers: _cabecerasSeguras(token),
          body: jsonEncode(reporte.aJsonRemoto()),
        ),
      );
      _verificarEstado(respuesta, operacion: 'envío del reporte ${reporte.codigo}');
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      return (json['id'] as num).toInt();
    } catch (error, pila) {
      _registrar('Fallo al enviar el reporte ${reporte.codigo}', error, pila);
      rethrow;
    }
  }

  /// Ejecuta la petición con el token vigente; si expiró (401) se
  /// re-autentica una sola vez y reintenta.
  Future<http.Response> _peticionAutenticada(
    Future<http.Response> Function(String token) peticion,
  ) async {
    final token = _token ?? await autenticar();
    final respuesta = await peticion(token).timeout(tiempoLimite);
    if (respuesta.statusCode != 401) return respuesta;
    final tokenNuevo = await autenticar();
    return peticion(tokenNuevo).timeout(tiempoLimite);
  }

  void _verificarEstado(http.Response respuesta, {required String operacion}) {
    if (respuesta.statusCode < 200 || respuesta.statusCode >= 300) {
      throw ExcepcionApi(
        'Error en $operacion',
        codigoEstado: respuesta.statusCode,
      );
    }
  }

  void _registrar(String mensaje, Object error, StackTrace pila) {
    developer.log(mensaje, name: 'FuenteRemota', error: error, stackTrace: pila);
  }

  void cerrar() => _cliente.close();
}
