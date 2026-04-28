import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../widgets/custom_text_field.dart';
import 'recuperar_password_screen.dart';
import 'home_screen.dart';

// HU-004 TA-012: Pantalla de inicio de sesión
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  // TA-013: Autenticar credenciales contra el API
  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    final svc = context.read<AuthService>();
    final res = await svc.login(email: _email.text.trim(), password: _password.text);
    if (!mounted) return;
    if (res['success'] == true) {
      // TA-014: Redirigir según rol tras autenticación exitosa
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['mensaje'] ?? 'Error')));
    }
  }

  @override
  void dispose() { _email.dispose(); _password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cargando = context.watch<AuthService>().cargando;
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Column(children: [
        SizedBox(height: h * 0.40,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset('assets/images/login.jpeg', fit: BoxFit.cover),
            Container(decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.black.withValues(alpha: 0.2), Colors.black.withValues(alpha: 0.6)]))),
            const Positioned(bottom: 28, left: 28, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.local_fire_department_rounded, color: Color(0xFFFF6B35), size: 28),
                SizedBox(width: 8),
                Text('SysGasProperi', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5)),
              ]),
              SizedBox(height: 4),
              Text('Distribución de Gas Properi', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ])),
          ])),
        Expanded(child: Container(
          color: Colors.white,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
            child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Bienvenido', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF222222))),
              const SizedBox(height: 4),
              const Text('Inicia sesión en tu cuenta', style: TextStyle(color: Color(0xFF888888), fontSize: 13)),
              const SizedBox(height: 24),
              CustomTextField(label: 'Correo electrónico', controller: _email,
                icon: Icons.email_outlined, keyboard: TextInputType.emailAddress,
                validator: (v) => (v?.contains('@') ?? false) ? null : 'Correo inválido'),
              const SizedBox(height: 14),
              CustomTextField(label: 'Contraseña', controller: _password,
                icon: Icons.lock_outline, obscure: true,
                validator: (v) => (v?.length ?? 0) >= 6 ? null : 'Mínimo 6 caracteres'),
              Align(alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecuperarPasswordScreen())),
                  child: const Text('¿Olvidaste tu contraseña?', style: TextStyle(fontSize: 12, color: Color(0xFFFF6B35))))),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, height: 52,
                child: ElevatedButton(onPressed: cargando ? null : _login,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B35),
                    elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: cargando ? const SizedBox(height: 22, width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('INGRESAR', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 15, color: Colors.white)))),
              ])),
            ),
          )),
        ]),
    );
  }
}
