import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/pedido_model.dart';
import '../services/pedido_service.dart';

// HU-015 HU-032: Pedidos asignados al conductor con detalle completo
class PedidosConductorScreen extends StatefulWidget {
  const PedidosConductorScreen({super.key});
  @override State<PedidosConductorScreen> createState() => _State();
}

class _State extends State<PedidosConductorScreen> {
  @override
  void initState() {
    super.initState();
    // TA-051: cargar pedidos asignados al conductor autenticado
    WidgetsBinding.instance.addPostFrameCallback((_) =>
      context.read<PedidoService>().misPedidos());
  }

  // HU-032 TA-102/104: Mostrar detalle del pedido con opción de llamar al cliente
  void _verDetalle(PedidoModel p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _DetallePedidoSheet(pedido: p),
    );
  }

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<PedidoService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis entregas'),
        actions: [
          // TA-052: contador de pedidos asignados
          Padding(padding: const EdgeInsets.only(right: 16),
            child: Center(child: Chip(
              label: Text('${svc.pedidos.length}'),
              backgroundColor: AppTheme.primary.withValues(alpha: 0.15)))),
        ],
      ),
      body: svc.cargando
        ? const Center(child: CircularProgressIndicator())
        : svc.pedidos.isEmpty
          ? const Center(child: Text('No tienes entregas asignadas.'))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: svc.pedidos.length,
              itemBuilder: (_, i) => _TarjetaEntrega(
                pedido: svc.pedidos[i],
                onTap: () => _verDetalle(svc.pedidos[i]),
              )),
    );
  }
}

class _TarjetaEntrega extends StatelessWidget {
  final PedidoModel pedido;
  final VoidCallback onTap;
  const _TarjetaEntrega({required this.pedido, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enRuta = pedido.estado == 'EN_RUTA';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: enRuta ? AppTheme.primary : AppTheme.warning,
          child: Icon(enRuta ? Icons.directions_car : Icons.inventory_2_outlined,
            color: Colors.white, size: 20)),
        title: Text('${pedido.cantidad} x ${pedido.tipoCilindro}',
          style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(pedido.direccionTexto, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (pedido.clienteNombre != null)
            Text(pedido.clienteNombre!, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        ]),
        trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      ),
    );
  }
}

// HU-032 TA-102: Detalle completo del pedido con datos del cliente
class _DetallePedidoSheet extends StatelessWidget {
  final PedidoModel pedido;
  const _DetallePedidoSheet({required this.pedido});

  Widget _fila(String label, String? valor) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(children: [
      Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
      Expanded(child: Text(valor ?? '—', overflow: TextOverflow.ellipsis)),
    ]));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('Detalle del pedido', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Spacer(),
          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        ]),
        const Divider(),
        _fila('Cliente',   pedido.clienteNombre),
        // TA-104: botón para llamar directamente al cliente
        if (pedido.clienteTelefono != null)
          OutlinedButton.icon(
            icon: const Icon(Icons.phone, size: 18),
            label: Text(pedido.clienteTelefono!),
            onPressed: () {/* url_launcher se integra al agregar el paquete */},
          ),
        const SizedBox(height: 8),
        _fila('Dirección',  pedido.direccionTexto),
        _fila('Tipo',       'Cilindro ${pedido.tipoCilindro}'),
        _fila('Cantidad',   '${pedido.cantidad}'),
        _fila('Horario',    pedido.horarioPreferido),
        _fila('Estado',     estadoPedidoLabels[pedido.estado]),
        _fila('Pago',       pedido.metodoPago == 'EFECTIVO' ? 'Efectivo' : 'Transferencia'),
      ]),
    );
  }
}
