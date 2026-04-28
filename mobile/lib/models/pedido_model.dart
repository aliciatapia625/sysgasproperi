// HU-005: Modelo de pedido que refleja el esquema del backend
class PedidoModel {
  final String id, tipoCilindro, estado, metodoPago;
  final int cantidad;
  final String direccionTexto;
  final double? lat, lng;
  final String? horarioPreferido, motivoCancelacion;
  final String? conductorId, conductorNombre, conductorTelefono;
  final String? clienteId, clienteNombre, clienteTelefono;
  final DateTime createdAt;

  PedidoModel({
    required this.id,            required this.tipoCilindro,
    required this.estado,        required this.metodoPago,
    required this.cantidad,      required this.direccionTexto,
    required this.createdAt,
    this.lat, this.lng, this.horarioPreferido, this.motivoCancelacion,
    this.conductorId, this.conductorNombre, this.conductorTelefono,
    this.clienteId,  this.clienteNombre,    this.clienteTelefono,
  });

  factory PedidoModel.fromJson(Map<String, dynamic> j) {
    final dir      = j['direccion']  as Map<String, dynamic>? ?? {};
    final cliente  = j['cliente'];
    final conductor = j['conductor'];
    return PedidoModel(
      id:           j['_id'] ?? j['id'] ?? '',
      tipoCilindro: j['tipoCilindro'] ?? '10kg',
      estado:       j['estado']       ?? 'PENDIENTE',
      metodoPago:   j['metodoPago']   ?? 'EFECTIVO',
      cantidad:     (j['cantidad'] ?? 1) as int,
      direccionTexto: dir['texto'] ?? '',
      lat: (dir['lat']  as num?)?.toDouble(),
      lng: (dir['lng']  as num?)?.toDouble(),
      horarioPreferido: j['horarioPreferido'],
      motivoCancelacion: j['motivoCancelacion'],
      conductorId:       conductor is Map ? conductor['_id']      : null,
      conductorNombre:   conductor is Map ? '${conductor['nombre']} ${conductor['apellido']}' : null,
      conductorTelefono: conductor is Map ? conductor['telefono'] : null,
      clienteId:         cliente is Map  ? cliente['_id']         : j['cliente'],
      clienteNombre:     cliente is Map  ? '${cliente['nombre']} ${cliente['apellido']}' : null,
      clienteTelefono:   cliente is Map  ? cliente['telefono']    : null,
      createdAt: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}

const Map<String, String> estadoPedidoLabels = {
  'PENDIENTE':  'Pendiente',
  'CONFIRMADO': 'Confirmado',
  'ASIGNADO':   'Asignado',
  'EN_RUTA':    'En ruta',
  'ENTREGADO':  'Entregado',
  'CANCELADO':  'Cancelado',
  'FALLIDO':    'Fallido',
};
