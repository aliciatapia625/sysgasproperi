import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/usuario_model.dart';
import 'auth_service.dart';

// HU-001, HU-002, HU-003: Servicio de gestión de usuarios
class UsuarioService extends ChangeNotifier {
  List<UsuarioModel> usuarios = [];
  bool cargando = false;
  int total = 0;

  // TA-002: Crear usuario vía POST y enviar credenciales temporales
  Future<Map<String, dynamic>> crear({required String nombre, required String apellido,
    required String email, String? telefono, required String rol, required String password}) async {
    _set(true);
    try {
      final res = await http.post(Uri.parse(ApiConfig.usuarios),
        headers: await AuthService.headers(),
        body: jsonEncode({'nombre': nombre, 'apellido': apellido, 'email': email,
          'rol': rol, 'password': password, if (telefono?.isNotEmpty ?? false) 'telefono': telefono}))
        .timeout(ApiConfig.timeout);
      final data = jsonDecode(res.body);
      if (res.statusCode == 201) {
        usuarios.insert(0, UsuarioModel.fromJson(data['usuario']));
      }
      _set(false);
      return {'success': data['success'], 'mensaje': data['mensaje']};
    } catch (_) { _set(false); return {'success': false, 'mensaje': 'Sin conexión.'}; }
  }

  // HU-001: Listar usuarios con filtros de búsqueda por nombre, rol y estado
  Future<void> listar({String? nombre, String? rol, bool? activo}) async {
    _set(true);
    try {
      final params = <String, String>{};
      if (nombre?.isNotEmpty ?? false) params['nombre'] = nombre!;
      if (rol != null && rol != 'TODOS') params['rol'] = rol;
      if (activo != null) params['activo'] = activo.toString();

      final uri = Uri.parse(ApiConfig.usuarios).replace(queryParameters: params);
      final res = await http.get(uri, headers: await AuthService.headers()).timeout(ApiConfig.timeout);
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        usuarios = (data['usuarios'] as List).map((u) => UsuarioModel.fromJson(u)).toList();
        total = data['total'] ?? 0;
      }
    } catch (_) {}
    _set(false);
  }

  // HU-002 TA-007: Actualizar datos editables del usuario
  Future<Map<String, dynamic>> actualizar(String id, {String? nombre, String? apellido,
    String? telefono, String? rol}) async {
    _set(true);
    try {
      final body = <String, dynamic>{
        if (nombre != null) 'nombre': nombre,
        if (apellido != null) 'apellido': apellido,
        if (telefono != null) 'telefono': telefono,
        if (rol != null) 'rol': rol,
      };
      final res = await http.put(Uri.parse(ApiConfig.usuario(id)),
        headers: await AuthService.headers(), body: jsonEncode(body)).timeout(ApiConfig.timeout);
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        final idx = usuarios.indexWhere((u) => u.id == id);
        if (idx != -1) usuarios[idx] = UsuarioModel.fromJson(data['usuario']);
      }
      _set(false);
      return {'success': data['success'], 'mensaje': data['mensaje']};
    } catch (_) { _set(false); return {'success': false, 'mensaje': 'Sin conexión.'}; }
  }

  // HU-003 TA-010: Activar o desactivar cuenta (el historial se conserva)
  Future<Map<String, dynamic>> cambiarEstado(String id) async {
    try {
      final res = await http.patch(Uri.parse(ApiConfig.estadoUsuario(id)),
        headers: await AuthService.headers()).timeout(ApiConfig.timeout);
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        final idx = usuarios.indexWhere((u) => u.id == id);
        if (idx != -1) usuarios[idx] = usuarios[idx].copyWith(activo: data['activo'] as bool);
        notifyListeners();
      }
      return {'success': data['success'], 'mensaje': data['mensaje']};
    } catch (_) { return {'success': false, 'mensaje': 'Sin conexión.'}; }
  }

  void _set(bool v) { cargando = v; notifyListeners(); }
}
