import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/pedido_service.dart';
import '../widgets/custom_text_field.dart';

// HU-005 TA-016: Formulario para crear un nuevo pedido de cilindros
class CrearPedidoScreen extends StatefulWidget {
  const CrearPedidoScreen({super.key});
  @override State<CrearPedidoScreen> createState() => _State();
}

class _State extends State<CrearPedidoScreen> {
  final _form      = GlobalKey<FormState>();
  final _direccion = TextEditingController();
  final _horario   = TextEditingController();
  final _cantidad  = TextEditingController(text: '1');
  String _tipo = '10kg';
  String _pago = 'EFECTIVO';

  // TA-018: Enviar pedido al API con validación de campos
  Future<void> _confirmar() async {
    if (!_form.currentState!.validate()) return;
    final svc = context.read<PedidoService>();
    final res = await svc.crear(
      tipoCilindro:    _tipo,
      cantidad:        int.parse(_cantidad.text),
      direccionTexto:  _direccion.text.trim(),
      horarioPreferido: _horario.text.trim().isEmpty ? null : _horario.text.trim(),
      metodoPago:      _pago,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['mensaje'])));
    if (res['success'] == true) Navigator.pop(context, true);
  }

  @override
  void dispose() { _direccion.dispose(); _horario.dispose(); _cantidad.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cargando = context.watch<PedidoService>().cargando;
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo pedido')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _form,
          child: Column(children: [
            // TA-016: Selección de tipo de cilindro
            DropdownButtonFormField<String>(
              value: _tipo,
              decoration: const InputDecoration(labelText: 'Tipo de cilindro'),
              items: ['10kg','15kg','45kg'].map((t) =>
                DropdownMenuItem(value: t, child: Text('Cilindro $t'))).toList(),
              onChanged: (v) => setState(() => _tipo = v!),
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Cantidad', controller: _cantidad,
              keyboard: TextInputType.number,
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return (n != null && n > 0) ? null : 'Ingresa una cantidad válida';
              }),
            const SizedBox(height: 12),
            // TA-017: Dirección de entrega (coordenadas via Maps — Sprint 3)
            CustomTextField(
              label: 'Dirección de entrega', controller: _direccion,
              validator: (v) => v!.trim().isNotEmpty ? null : 'Requerido'),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Horario preferido (opcional)', controller: _horario),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _pago,
              decoration: const InputDecoration(labelText: 'Método de pago'),
              items: const [
                DropdownMenuItem(value: 'EFECTIVO',      child: Text('Efectivo')),
                DropdownMenuItem(value: 'TRANSFERENCIA', child: Text('Transferencia')),
              ],
              onChanged: (v) => setState(() => _pago = v!),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: cargando ? null : _confirmar,
              child: cargando
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Confirmar pedido'),
            ),
          ]),
        ),
      ),
    );
  }
}
