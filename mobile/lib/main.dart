import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/app_theme.dart';
import 'services/auth_service.dart';
import 'services/usuario_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

// HU-004 TA-012: Punto de entrada — inicializa proveedores y verifica sesión activa
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => AuthService()),
    ChangeNotifierProvider(create: (_) => UsuarioService()),
  ], child: const SysGasApp()));
}

class SysGasApp extends StatelessWidget {
  const SysGasApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SysGasProperi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const _EntryPoint(),
    );
  }
}

// TA-012: Verificar token almacenado al iniciar la app
class _EntryPoint extends StatelessWidget {
  const _EntryPoint();
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: context.read<AuthService>().inicializar(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final autenticado = context.watch<AuthService>().autenticado;
        return autenticado ? const HomeScreen() : const LoginScreen();
      },
    );
  }
}
