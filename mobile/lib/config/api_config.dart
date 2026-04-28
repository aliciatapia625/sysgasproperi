// Configuración de endpoints de la API
class ApiConfig {
  static const String _base = 'http://10.0.2.2:3000/api';

  // Sprint 1
  static String get login              => '$_base/auth/login';
  static String get recuperarPassword  => '$_base/auth/recuperar-password';
  static String get restablecerPassword => '$_base/auth/restablecer-password';
  static String get perfil             => '$_base/auth/perfil';
  static String get usuarios           => '$_base/usuarios';
  static String usuario(String id)     => '$_base/usuarios/$id';
  static String estadoUsuario(String id) => '$_base/usuarios/$id/estado';

  // Sprint 2
  static String get pedidos            => '$_base/pedidos';
  static String get pedidosHistorial   => '$_base/pedidos/historial';
  static String get pedidosPendientes  => '$_base/pedidos/pendientes';
  static String get misPedidos         => '$_base/pedidos/mis-pedidos';
  static String pedido(String id)      => '$_base/pedidos/$id';
  static String pedidoConductor(String id) => '$_base/pedidos/$id/conductor';
  static String get conductoresDisponibles => '$_base/conductores/disponibles';
  static String get asignaciones       => '$_base/asignaciones';

  static const timeout = Duration(seconds: 15);
}
