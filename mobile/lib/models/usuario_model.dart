// HU-001: Modelo de usuario que refleja el esquema del backend
class UsuarioModel {
  final String id, nombre, apellido, email, rol;
  final String? telefono;
  final bool activo;

  UsuarioModel({
    required this.id, required this.nombre, required this.apellido,
    required this.email, required this.rol, this.telefono, required this.activo,
  });

  String get nombreCompleto => '$nombre $apellido';

  factory UsuarioModel.fromJson(Map<String, dynamic> j) => UsuarioModel(
    id: j['_id'] ?? j['id'] ?? '',
    nombre: j['nombre'] ?? '',
    apellido: j['apellido'] ?? '',
    email: j['email'] ?? '',
    rol: j['rol'] ?? 'CLIENTE',
    telefono: j['telefono'],
    activo: j['activo'] ?? true,
  );

  UsuarioModel copyWith({ String? nombre, String? apellido, String? telefono, String? rol, bool? activo }) =>
    UsuarioModel(id: id, nombre: nombre ?? this.nombre, apellido: apellido ?? this.apellido,
      email: email, rol: rol ?? this.rol, telefono: telefono ?? this.telefono, activo: activo ?? this.activo);
}

const Map<String, String> rolLabels = {
  'ADMINISTRADOR': 'Administrador',
  'DESPACHADOR': 'Despachador',
  'CONDUCTOR': 'Conductor',
  'CLIENTE': 'Cliente',
};
