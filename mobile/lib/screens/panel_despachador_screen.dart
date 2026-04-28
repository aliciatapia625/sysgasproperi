import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/pedido_model.dart';
import '../services/pedido_service.dart';

// HU-010 HU-011 HU-012: Panel del despachador — pedidos pendientes y conductores disponibles
class PanelDespachadorScreen extends StatefulWidget {
  const PanelDespachadorScreen({super.key});
  @override State<PanelDespachadorScreen> createState() => _State();
}

class _State extends State<PanelDespachadorScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
    // TA-034: auto-actualización del panel cada 30 segundos
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _cargar());
  }

  void _cargar() {
    final svc = context.read<PedidoService>();
    svc.pendientes();
    svc.cargarConductores();
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  // HU-012 TA-039: Diálogo de asignación de pedido a conductor seleccionado
  Future<void> _mostrarAsignar(PedidoModel pedido) async {
    final svc = context.read<PedidoService>();
    String? seleccionado;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: const Text('Asignar conductor'),
          content: SizedBox(
            width: double.maxFinite,
            child: svc.conductores.isEmpty
              ? const Text('No hay conductores disponibles.')
              : ListView(shrinkWrap: true, children: svc.conductores.map((c) {
                  final nombre = '${c['nombre']} ${c['apellido']}';
                  final activos = c['pedidosActivos'] ?? 0;
                  return RadioListTile<String>(
                    value: c['_id'],
                    groupValue: seleccionado,
                    title: Text(nombre),
                    subtitle: Text('Pedidos activos: $activos'),
                    onChanged: (v) => set(() => seleccionado = v),
                  );
                }).toList()),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: seleccionado == null ? null : () => Navigator.pop(ctx, true),
              child: const Text('Asignar')),
          ],
        )),
    );

    if (ok == true && seleccionado != null && mounted) {
      final res = await svc.asignar(pedido.id, seleccionado!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['mensaje'])));
        if (res['success'] == true) svc.cargarConductores();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<PedidoService>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Panel despachador'),
          bottom: TabBar(tabs: [
            Tab(text: 'Pendientes (${svc.total})'),
            Tab(text: 'Conductores (${svc.conductores.length})'),
          ]),
        ),
        body: TabBarView(children: [
          // Tab 1: pedidos sin asignar
          _TabPendientes(pedidos: svc.pedidos, cargando: svc.cargando, onAsignar: _mostrarAsignar),
          // Tab 2: conductores disponibles
          _TabConductores(conductores: svc.conductores, cargando: svc.cargando),
        ]),
      ),
    );
  }
}

class _TabPendientes extends StatelessWidget {
  final List<PedidoModel> pedidos;
  final bool cargando;
  final void Function(PedidoModel) onAsignar;
  const _TabPendientes({required this.pedidos, required this.cargando, required this.onAsignar});

  @override
  Widget build(BuildContext context) {
    if (cargando) return const Center(child: CircularProgressIndicator());
    if (pedidos.isEmpty) return const Center(child: Text('No hay pedidos pendientes.'));
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: pedidos.length,
      itemBuilder: (_, i) {
        final p = pedidos[i];
        return Card(child: ListTile(
          leading: const CircleAvatar(backgroundColor: AppTheme.warning,
            child: Icon(Icons.local_shipping_outlined, color: Colors.white, size: 20)),
          title: Text('${p.cantidad} x ${p.tipoCilindro}', style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // TA-035: dirección del pedido (coordenadas GPS disponibles si se registraron)
            Text(p.direccionTexto, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (p.clienteNombre != null) Text('Cliente: ${p.clienteNombre}',
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          ]),
          trailing: TextButton(
            onPressed: () => onAsignar(p),
            child: const Text('Asignar')),
        ));
      });
  }
}

class _TabConductores extends StatelessWidget {
  final List<Map<String, dynamic>> conductores;
  final bool cargando;
  const _TabConductores({required this.conductores, required this.cargando});

  @override
  Widget build(BuildContext context) {
    if (cargando) return const Center(child: CircularProgressIndicator());
    if (conductores.isEmpty) return const Center(child: Text('No hay conductores registrados.'));
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: conductores.length,
      itemBuilder: (_, i) {
        final c = conductores[i];
        final nombre  = '${c['nombre']} ${c['apellido']}';
        final activos = c['pedidosActivos'] ?? 0;
        // TA-038: ubicación en tiempo real se integra en Sprint 3 con tracking GPS
        return Card(child: ListTile(
          leading: CircleAvatar(
            backgroundColor: activos == 0 ? AppTheme.success : AppTheme.primary,
            child: Text('${nombre[0]}', style: const TextStyle(color: Colors.white))),
          title: Text(nombre),
          subtitle: Text(c['telefono'] ?? ''),
          trailing: Chip(
            label: Text('$activos activos', style: const TextStyle(fontSize: 11)),
            backgroundColor: activos == 0
              ? AppTheme.success.withValues(alpha: 0.15)
              : AppTheme.primary.withValues(alpha: 0.15)),
        ));
      });
  }
}
