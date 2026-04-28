import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pedido_model.dart';
import '../services/pedido_service.dart';
import '../widgets/custom_text_field.dart';

// HU-006 TA-020: Pantalla de edición de pedido pendiente
class EditarPedidoScreen extends StatefulWidget {
  final PedidoModel pedido;
  const EditarPedidoScreen({super.key, required this.pedido});
  @override State<EditarPedidoScreen> createState() => _State();
}

class _State extends State<EditarPedidoScreen> {
  final _form     = GlobalKey<FormState>();
  late final _cant = TextEditingController(text: '${widget.pedido.cantidad}');
  late final _dir  = TextEditingController(text: widget.pedido.direccionTexto);
  late final _hora = TextEditingController(text: widget.pedido.horarioPreferido ?? '');
  late String _tipo = widget.pedido.tipoCilindro;

  // TA-021/022: Guardar cambios y revalidar disponibilidad en el backend
  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    final res = await context.read<PedidoService>().actualizar(widget.pedido.id,
      tipoCilindro: _tipo, cantidad: int.parse(_cant.text),
      direccionTexto: _dir.text.trim(), horarioPreferido: _hora.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['mensaje'])));
    if (res['success'] == true) Navigator.pop(context);
  }

  @override
  void dispose() { _cant.dispose(); _dir.dispose(); _hora.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cargando = context.watch<PedidoService>().cargando;
    return Scaffold(
      appBar: AppBar(title: const Text('Editar pedido')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(key: _form, child: Column(children: [
          DropdownButtonFormField<String>(
            value: _tipo,
            decoration: const InputDecoration(labelText: 'Tipo de cilindro'),
            items: ['10kg','15kg','45kg'].map((t) =>
              DropdownMenuItem(value: t, child: Text('Cilindro $t'))).toList(),
            onChanged: (v) => setState(() => _tipo = v!)),
          const SizedBox(height: 12),
          CustomTextField(
            label: 'Cantidad', controller: _cant, keyboard: TextInputType.number,
            validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : 'Cantidad inválida'),
          const SizedBox(height: 12),
          CustomTextField(
            label: 'Dirección', controller: _dir,
            validator: (v) => v!.trim().isNotEmpty ? null : 'Requerido'),
          const SizedBox(height: 12),
          CustomTextField(label: 'Horario preferido (opcional)', controller: _hora),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: cargando ? null : _guardar,
            child: cargando
              ? const SizedBox(height: 20, width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Guardar cambios')),
        ])),
      ),
    );
  }
}
