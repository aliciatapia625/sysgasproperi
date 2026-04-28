import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/usuario_model.dart';
import '../services/usuario_service.dart';
import '../widgets/custom_text_field.dart';

// HU-002 TA-006: Formulario de edición de datos del usuario existente
class EditarUsuarioScreen extends StatefulWidget {
  final UsuarioModel usuario;
  const EditarUsuarioScreen({super.key, required this.usuario});
  @override State<EditarUsuarioScreen> createState() => _State();
}

class _State extends State<EditarUsuarioScreen> {
  final _form = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.usuario.nombre);
  late final _apellido = TextEditingController(text: widget.usuario.apellido);
  late final _telefono = TextEditingController(text: widget.usuario.telefono ?? '');
  late String _rol = widget.usuario.rol;

  // TA-007: Actualizar los campos permitidos del usuario
  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    final svc = context.read<UsuarioService>();
    final res = await svc.actualizar(widget.usuario.id,
      nombre: _nombre.text.trim(), apellido: _apellido.text.trim(),
      telefono: _telefono.text.trim(), rol: _rol);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['mensaje'] ?? '')));
    // TA-008: Regresar a la lista si la actualización fue exitosa
    if (res['success'] == true) Navigator.pop(context);
  }

  @override
  void dispose() { _nombre.dispose(); _apellido.dispose(); _telefono.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cargando = context.watch<UsuarioService>().cargando;
    return Scaffold(
      appBar: AppBar(title: const Text('Editar usuario')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _form,
          child: Column(children: [
            CustomTextField(label: 'Nombre', controller: _nombre,
              validator: (v) => v!.isNotEmpty ? null : 'Requerido'),
            const SizedBox(height: 12),
            CustomTextField(label: 'Apellido', controller: _apellido,
              validator: (v) => v!.isNotEmpty ? null : 'Requerido'),
            const SizedBox(height: 12),
            CustomTextField(label: 'Teléfono', controller: _telefono, keyboard: TextInputType.phone),
            const SizedBox(height: 12),
            // TA-008: El cambio de rol también se permite desde esta pantalla
            RolDropdown(value: _rol, onChanged: (v) => setState(() => _rol = v!)),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: cargando ? null : _guardar,
                child: cargando
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Guardar cambios'))),
          ]),
        ),
      ),
    );
  }
}
