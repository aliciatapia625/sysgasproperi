import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/pedido_model.dart';
import 'auth_service.dart';

// HU-005 HU-006 HU-007 HU-008 HU-010 HU-011 HU-012 HU-015 HU-032
class PedidoService extends ChangeNotifier {
  List<PedidoModel> pedidos = [];
  List<Map<String, dynamic>> conductores = [];
  bool cargando = false;
  int total = 0;

  // HU-005 TA-018: Crear pedido con reserva de inventario
  Future<Map<String, dynamic>> crear({
    required String tipoCilindro, required int cantidad,
    required String direccionTexto, String? lat, String? lng,
    String? horarioPreferido, String metodoPago = 'EFECTIVO',
  }) async {
    _set(true);
    try {
      final body = {
        'tipoCilindro': tipoCilindro, 'cantidad': cantidad,
        'metodoPago': metodoPago,
        'direccion': {
          'texto': direccionTexto,
          if (lat != null) 'lat': double.tryParse(lat),
          if (lng != null) 'lng': double.tryParse(lng),
        },
        if (horarioPreferido?.isNotEmpty ?? false) 'horarioPreferido': horarioPreferido,
      };
      final res = await http.post(Uri.parse(ApiConfig.pedidos),
        headers: await AuthService.headers(), body: jsonEncode(body))
        .timeout(ApiConfig.timeout);
      final data = jsonDecode(res.body);
      _set(false);
      return {'success': data['success'], 'mensaje': data['mensaje'] ?? ''};
    } catch (_) { _set(false); return {'success': false, 'mensaje': 'Sin conexión.'}; }
  }

  // HU-008 TA-027: Historial del cliente con filtros opcionales
  Future<void> historial({String? estado}) async {
    _set(true);
    try {
      final params = <String, String>{};
      if (estado != null && estado != 'TODOS') params['estado'] = estado;
      final uri = Uri.parse(ApiConfig.pedidosHistorial).replace(queryParameters: params);
      final res = await http.get(uri, headers: await AuthService.headers()).timeout(ApiConfig.timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        pedidos = (data['pedidos'] as List).map((p) => PedidoModel.fromJson(p)).toList();
      }
    } catch (_) {}
    _set(false);
  }

  // HU-010 TA-033: Pedidos pendientes para el panel del despachador
  Future<void> pendientes() async {
    _set(true);
    try {
      final res = await http.get(Uri.parse(ApiConfig.pedidosPendientes),
        headers: await AuthService.headers()).timeout(ApiConfig.timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        pedidos = (data['pedidos'] as List).map((p) => PedidoModel.fromJson(p)).toList();
        total   = data['total'] ?? 0;
      }
    } catch (_) {}
    _set(false);
  }

  // HU-006 TA-021: Modificar pedido pendiente
  Future<Map<String, dynamic>> actualizar(String id, {
    String? tipoCilindro, int? cantidad, String? direccionTexto, String? horarioPreferido,
  }) async {
    _set(true);
    try {
      final body = <String, dynamic>{
        if (tipoCilindro     != null) 'tipoCilindro': tipoCilindro,
        if (cantidad         != null) 'cantidad': cantidad,
        if (horarioPreferido != null) 'horarioPreferido': horarioPreferido,
        if (direccionTexto   != null) 'direccion': {'texto': direccionTexto},
      };
      final res = await http.put(Uri.parse(ApiConfig.pedido(id)),
        headers: await AuthService.headers(), body: jsonEncode(body))
        .timeout(ApiConfig.timeout);
      final data = jsonDecode(res.body);
      _set(false);
      return {'success': data['success'], 'mensaje': data['mensaje'] ?? ''};
    } catch (_) { _set(false); return {'success': false, 'mensaje': 'Sin conexión.'}; }
  }

  // HU-007 TA-024/025: Cancelar pedido y liberar inventario
  Future<Map<String, dynamic>> cancelar(String id, String motivo) async {
    _set(true);
    try {
      final res = await http.delete(Uri.parse(ApiConfig.pedido(id)),
        headers: await AuthService.headers(), body: jsonEncode({'motivo': motivo}))
        .timeout(ApiConfig.timeout);
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) pedidos.removeWhere((p) => p.id == id);
      _set(false);
      return {'success': data['success'], 'mensaje': data['mensaje'] ?? ''};
    } catch (_) { _set(false); return {'success': false, 'mensaje': 'Sin conexión.'}; }
  }

  // HU-011 TA-037: Lista de conductores disponibles con carga actual
  Future<void> cargarConductores() async {
    try {
      final res = await http.get(Uri.parse(ApiConfig.conductoresDisponibles),
        headers: await AuthService.headers()).timeout(ApiConfig.timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        conductores = List<Map<String, dynamic>>.from(data['conductores']);
        notifyListeners();
      }
    } catch (_) {}
  }

  // HU-012 TA-040: Asignar pedido a conductor seleccionado
  Future<Map<String, dynamic>> asignar(String pedidoId, String conductorId) async {
    _set(true);
    try {
      final res = await http.post(Uri.parse(ApiConfig.asignaciones),
        headers: await AuthService.headers(),
        body: jsonEncode({'pedidoId': pedidoId, 'conductorId': conductorId}))
        .timeout(ApiConfig.timeout);
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) pedidos.removeWhere((p) => p.id == pedidoId);
      _set(false);
      return {'success': data['success'], 'mensaje': data['mensaje'] ?? ''};
    } catch (_) { _set(false); return {'success': false, 'mensaje': 'Sin conexión.'}; }
  }

  // HU-015 TA-051: Pedidos asignados al conductor autenticado
  Future<void> misPedidos() async {
    _set(true);
    try {
      final res = await http.get(Uri.parse(ApiConfig.misPedidos),
        headers: await AuthService.headers()).timeout(ApiConfig.timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        pedidos = (data['pedidos'] as List).map((p) => PedidoModel.fromJson(p)).toList();
      }
    } catch (_) {}
    _set(false);
  }

  void _set(bool v) { cargando = v; notifyListeners(); }
}
