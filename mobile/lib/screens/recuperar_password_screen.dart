import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../widgets/custom_text_field.dart';

// HU-004 TA-015: Pantalla de recuperación de contraseña (flujo dos pasos)
class RecuperarPasswordScreen extends StatefulWidget {
  const RecuperarPasswordScreen({super.key});
  @override State<RecuperarPasswordScreen> createState() => _State();
}

class _State extends State<RecuperarPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _tokenCtrl = TextEditingController();
  final _pass1Ctrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  final _form1 = GlobalKey<FormState>();
  final _form2 = GlobalKey<FormState>();
  bool _paso2 = false;
  bool _cargando = false;
  String? _token;

  // TA-015: Solicitar código de recuperación al correo
  Future<void> _solicitar() async {
    if (!_form1.currentState!.validate()) return;
    setState(() => _cargando = true);
    final res = await context.read<AuthService>().solicitarRecuperacion(_emailCtrl.text.trim());
    if (!mounted) return;
    setState(() => _cargando = false);
    if (res['success'] == true) {
      setState(() { _paso2 = true; _token = _tokenCtrl.text; });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['mensaje'] ?? 'Error')));
    }
  }

  // TA-015: Restablecer contraseña con el token recibido por correo
  Future<void> _restablecer() async {
    if (!_form2.currentState!.validate()) return;
    if (_pass1Ctrl.text != _pass2Ctrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Las contraseñas no coinciden')));
      return;
    }
    setState(() => _cargando = true);
    final res = await context.read<AuthService>().restablecerPassword(
      email: _emailCtrl.text.trim(), token: _tokenCtrl.text.trim(), nuevaPassword: _pass1Ctrl.text);
    if (!mounted) return;
    setState(() => _cargando = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['mensaje'] ?? '')));
    if (res['success'] == true) Navigator.pop(context);
  }

  @override
  void dispose() { _emailCtrl.dispose(); _tokenCtrl.dispose(); _pass1Ctrl.dispose(); _pass2Ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)])),
        child: Column(children: [
          SizedBox(height: h * 0.22,
            child: Stack(children: [
              Align(alignment: Alignment.centerLeft,
                child: IconButton(padding: const EdgeInsets.only(left: 16, top: 32),
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context))),
              const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                SizedBox(height: 16),
                Icon(Icons.lock_reset_rounded, size: 52, color: Colors.white),
                SizedBox(height: 8),
                Text('Recuperar acceso', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                SizedBox(height: 4),
                Text('Te enviaremos un código por correo', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ])),
            ])),
          Expanded(child: Container(
            decoration: const BoxDecoration(color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
              child: !_paso2
                ? Form(key: _form1, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Paso 1 de 2', style: TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 4),
                    const Text('Ingresa tu correo', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF222222))),
                    const SizedBox(height: 4),
                    const Text('Recibirás un código para restablecer tu contraseña.', style: TextStyle(color: Color(0xFF888888), fontSize: 13)),
                    const SizedBox(height: 28),
                    CustomTextField(label: 'Correo electrónico', controller: _emailCtrl,
                      icon: Icons.email_outlined, keyboard: TextInputType.emailAddress,
                      validator: (v) => (v?.contains('@') ?? false) ? null : 'Correo inválido'),
                    const SizedBox(height: 24),
                    SizedBox(width: double.infinity, height: 52,
                      child: ElevatedButton(onPressed: _cargando ? null : _solicitar,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B35),
                          elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        child: _cargando ? const SizedBox(height: 22, width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('ENVIAR CÓDIGO', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 15, color: Colors.white)))),
                  ]))
                : Form(key: _form2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Paso 2 de 2', style: TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 4),
                    const Text('Nueva contraseña', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF222222))),
                    const SizedBox(height: 4),
                    const Text('Ingresa el código recibido y tu nueva contraseña.', style: TextStyle(color: Color(0xFF888888), fontSize: 13)),
                    const SizedBox(height: 28),
                    CustomTextField(label: 'Código de verificación', controller: _tokenCtrl,
                      icon: Icons.pin_outlined,
                      validator: (v) => v!.isNotEmpty ? null : 'Requerido'),
                    const SizedBox(height: 16),
                    CustomTextField(label: 'Nueva contraseña', controller: _pass1Ctrl,
                      icon: Icons.lock_outline, obscure: true,
                      validator: (v) => (v?.length ?? 0) >= 6 ? null : 'Mínimo 6 caracteres'),
                    const SizedBox(height: 16),
                    CustomTextField(label: 'Confirmar contraseña', controller: _pass2Ctrl,
                      icon: Icons.lock_outline, obscure: true,
                      validator: (v) => v!.isNotEmpty ? null : 'Requerido'),
                    const SizedBox(height: 24),
                    SizedBox(width: double.infinity, height: 52,
                      child: ElevatedButton(onPressed: _cargando ? null : _restablecer,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B35),
                          elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        child: _cargando ? const SizedBox(height: 22, width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('RESTABLECER', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 15, color: Colors.white)))),
                  ])),
            ),
          )),
        ]),
      ),
    );
  }} 