import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/pedido_model.dart';
import '../services/pedido_service.dart';
import '../widgets/custom_text_field.dart';
import 'crear_pedido_screen.dart';
import 'editar_pedido_screen.dart';

// HU-008 HU-006 HU-007: Historial de pedidos del cliente con edición y cancelación
class MisPedidosScreen extends StatefulWidget {
  const MisPedidosScreen({super.key});
  @override State<MisPedidosScreen> createState() => _State();
}

class _State extends State<MisPedidosScreen> {
  String _filtro = 'TODOS';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  void _cargar() => context.read<PedidoService>().historial(estado: _filtro);

  // HU-007 TA-023: Confirmar cancelación con motivo antes de ejecutar
  Future<void> _cancelar(PedidoModel p) async {
    final motivo = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar pedido'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('¿Estás seguro? Indica el motivo:'),
          const SizedBox(height: 12),
          CustomTextField(label: 'Motivo', controller: motivo),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Volver')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Cancelar pedido')),
        ],
      ),
    );
    if (ok == true && mounted) {
      final res = await context.read<PedidoService>().cancelar(p.id, motivo.text.trim().isEmpty ? 'Sin motivo' : motivo.text.trim());
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['mensaje'])));
    }
    motivo.dispose();
  }

  // HU-006 TA-020: Ir a pantalla de edición del pedido pendiente
  Future<void> _editar(PedidoModel p) async {
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => EditarPedidoScreen(pedido: p)));
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<PedidoService>();
    final filtros = ['TODOS', 'PENDIENTE', 'ASIGNADO', 'EN_RUTA', 'ENTREGADO', 'CANCELADO'];
    return Scaffold(
      appBar: AppBar(title: const Text('Mis pedidos')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo pedido'),
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider(
              create: (_) => PedidoService(),
              child: const CrearPedidoScreen())));
          _cargar();
        }),
      body: Column(children: [
        // Chips de filtro por estado
        SizedBox(height: 44, child: ListView(
          scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          children: filtros.map((f) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(estadoPedidoLabels[f] ?? f),
              selected: _filtro == f,
              onSelected: (_) { setState(() => _filtro = f); _cargar(); }),
          )).toList())),
        if (svc.cargando) const LinearProgressIndicator(),
        Expanded(child: svc.pedidos.isEmpty && !svc.cargando
          ? const Center(child: Text('No hay pedidos.'))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: svc.pedidos.length,
              itemBuilder: (_, i) => _TarjetaPedido(
                pedido: svc.pedidos[i],
                onEditar: () => _editar(svc.pedidos[i]),
                onCancelar: () => _cancelar(svc.pedidos[i]),
              ))),
      ]),
    );
  }
}

class _TarjetaPedido extends StatelessWidget {
  final PedidoModel pedido;
  final VoidCallback onEditar, onCancelar;
  const _TarjetaPedido({required this.pedido, required this.onEditar, required this.onCancelar});

  Color _colorEstado() => switch (pedido.estado) {
    'ENTREGADO' => AppTheme.success,
    'CANCELADO' || 'FALLIDO' => AppTheme.danger,
    'EN_RUTA'   => AppTheme.primary,
    _ => AppTheme.warning,
  };

  @override
  Widget build(BuildContext context) {
    final puedeEditar   = pedido.estado == 'PENDIENTE';
    final puedeCancelar = ['PENDIENTE','CONFIRMADO'].contains(pedido.estado);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _colorEstado().withValues(alpha: 0.15),
          child: Text(pedido.tipoCilindro, style: TextStyle(fontSize: 11, color: _colorEstado(), fontWeight: FontWeight.bold))),
        title: Text('${pedido.cantidad} x ${pedido.tipoCilindro}', style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(pedido.direccionTexto, maxLines: 1, overflow: TextOverflow.ellipsis),
          Chip(
            label: Text(estadoPedidoLabels[pedido.estado] ?? pedido.estado,
              style: const TextStyle(fontSize: 11)),
            backgroundColor: _colorEstado().withValues(alpha: 0.12),
            padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
        ]),
        trailing: (puedeEditar || puedeCancelar)
          ? PopupMenuButton<String>(
              onSelected: (v) => v == 'editar' ? onEditar() : onCancelar(),
              itemBuilder: (_) => [
                if (puedeEditar)   const PopupMenuItem(value: 'editar',   child: Text('Editar')),
                if (puedeCancelar) const PopupMenuItem(value: 'cancelar', child: Text('Cancelar')),
              ])
          : null,
      ),
    );
  }
}

