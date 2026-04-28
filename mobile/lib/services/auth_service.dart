import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/usuario_model.dart';

// HU-004: Servicio de autenticación (login, recuperación, perfil)
class AuthService extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _key = 'jwt_token';

  UsuarioModel? _usuario;
  bool cargando = false;

  UsuarioModel? get usuario => _usuario;
  bool get autenticado => _usuario != null;

  Future<void> inicializar() async {
    final token = await _storage.read(key: _key);
    if (token != null) await _cargarPerfil(token);
  }

  static Future<Map<String, String>> headers() async {
    final token = await const FlutterSecureStorage().read(key: _key);
    return {'Content-Type': 'application/json', if (token != null) 'Authorization': 'Bearer $token'};
  }

  // TA-013: Login con validación de credenciales y retorno de JWT
  Future<Map<String, dynamic>> login({required String email, required String password}) async {
    _set(cargando: true);
    try {
      final res = await http.post(Uri.parse(ApiConfig.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}))
        .timeout(ApiConfig.timeout);
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        await _storage.write(key: _key, value: data['token']);
        _usuario = UsuarioModel.fromJson(data['usuario']);
        // TA-014: retorna el rol para redirección dinámica
        _set(cargando: false);
        return {'success': true, 'rol': _usuario!.rol};
      }
      _set(cargando: false);
      return {'success': false, 'mensaje': data['mensaje']};
    } catch (_) {
      _set(cargando: false);
      return {'success': false, 'mensaje': 'Sin conexión.'};
    }
  }

  // TA-015: Solicitar código de recuperación por email
  Future<Map<String, dynamic>> solicitarRecuperacion(String email) async {
    _set(cargando: true);
    try {
      final res = await http.post(Uri.parse(ApiConfig.recuperarPassword),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode({'email': email}))
        .timeout(ApiConfig.timeout);
      final data = jsonDecode(res.body);
      _set(cargando: false);
      return {'success': data['success'], 'mensaje': data['mensaje']};
    } catch (_) { _set(cargando: false); return {'success': false, 'mensaje': 'Sin conexión.'}; }
  }

  // TA-015: Restablecer contraseña con código recibido
  Future<Map<String, dynamic>> restablecerPassword({required String email, required String token, required String nuevaPassword}) async {
    _set(cargando: true);
    try {
      final res = await http.post(Uri.parse(ApiConfig.restablecerPassword),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'token': token, 'nuevaPassword': nuevaPassword}))
        .timeout(ApiConfig.timeout);
      final data = jsonDecode(res.body);
      _set(cargando: false);
      return {'success': data['success'], 'mensaje': data['mensaje']};
    } catch (_) { _set(cargando: false); return {'success': false, 'mensaje': 'Sin conexión.'}; }
  }

  Future<void> cerrarSesion() async {
    await _storage.delete(key: _key);
    _usuario = null;
    notifyListeners();
  }

  Future<void> _cargarPerfil(String token) async {
    try {
      final res = await http.get(Uri.parse(ApiConfig.perfil),
        headers: {'Authorization': 'Bearer $token'}).timeout(ApiConfig.timeout);
      if (res.statusCode == 200) _usuario = UsuarioModel.fromJson(jsonDecode(res.body)['usuario']);
      else await _storage.delete(key: _key);
    } catch (_) { await _storage.delete(key: _key); }
    notifyListeners();
  }

  void _set({required bool cargando}) { this.cargando = cargando; notifyListeners(); }
}
