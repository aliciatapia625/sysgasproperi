import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/usuario_service.dart';
import '../widgets/custom_text_field.dart';

// HU-001 TA-001: Formulario de registro de nuevo usuario
class RegistroUsuarioScreen extends StatefulWidget {
  const RegistroUsuarioScreen({super.key});
  @override State<RegistroUsuarioScreen> createState() => _State();
}

class _State extends State<RegistroUsuarioScreen> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellido = TextEditingController();
  final _email = TextEditingController();
  final _telefono = TextEditingController();
  final _password = TextEditingController();
  String _rol = 'CLIENTE';

  // TA-002: Enviar datos del nuevo usuario y activar envío de credenciales
  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    final svc = context.read<UsuarioService>();
    final res = await svc.crear(
      nombre: _nombre.text.trim(), apellido: _apellido.text.trim(),
      email: _email.text.trim(), telefono: _telefono.text.trim(),
      rol: _rol, password: _password.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['mensaje'] ?? '')));
    if (res['success'] == true) Navigator.pop(context);
  }

  @override
  void dispose() { _nombre.dispose(); _apellido.dispose(); _email.dispose(); _telefono.dispose(); _password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cargando = context.watch<UsuarioService>().cargando;
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar usuario')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _form,
          child: Column(children: [
            // TA-003: Campos obligatorios nombre, apellido, correo y rol
            CustomTextField(label: 'Nombre', controller: _nombre,
              validator: (v) => v!.isNotEmpty ? null : 'Requerido'),
            const SizedBox(height: 12),
            CustomTextField(label: 'Apellido', controller: _apellido,
              validator: (v) => v!.isNotEmpty ? null : 'Requerido'),
            const SizedBox(height: 12),
            CustomTextField(label: 'Correo', controller: _email, keyboard: TextInputType.emailAddress,
              validator: (v) => (v?.contains('@') ?? false) ? null : 'Correo inválido'),
            const SizedBox(height: 12),
            // TA-004: Teléfono es opcional
            CustomTextField(label: 'Teléfono (opcional)', controller: _telefono,
              keyboard: TextInputType.phone),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Contraseña',
              controller: _password,
              obscure: true,
              validator: (v) => (v != null && v.length >= 6) ? null : 'Mínimo 6 caracteres'),
            const SizedBox(height: 12),
            RolDropdown(value: _rol, onChanged: (v) => setState(() => _rol = v!)),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: cargando ? null : _guardar,
                child: cargando
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Registrar usuario'))),
          ]),
        ),
      ),
    );
  }
}
