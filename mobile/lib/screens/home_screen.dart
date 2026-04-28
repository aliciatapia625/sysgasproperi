import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/pedido_service.dart';
import 'lista_usuarios_screen.dart';
import 'mis_pedidos_screen.dart';
import 'panel_despachador_screen.dart';
import 'pedidos_conductor_screen.dart';
import 'login_screen.dart';

// TA-014: Pantalla principal con accesos según el rol del usuario autenticado
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // TA-014: Navegar a pantalla envuelta en su PedidoService provider
  void _irConPedidoService(BuildContext ctx, Widget screen) =>
    Navigator.push(ctx, MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => PedidoService(),
        child: screen,
      )));

  @override
  Widget build(BuildContext context) {
    final auth    = context.watch<AuthService>();
    final usuario = auth.usuario;
    final rol     = usuario?.rol ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text('Hola, ${usuario?.nombre ?? ''}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await auth.cerrarSesion();
              if (context.mounted) Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            }),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Rol: $rol', style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),

          // ADMINISTRADOR — Sprint 1
          if (rol == 'ADMINISTRADOR') ...[
            ElevatedButton.icon(
              icon: const Icon(Icons.people),
              label: const Text('Gestionar usuarios'),
              onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ListaUsuariosScreen()))),
          ],

          // DESPACHADOR — Sprint 2
          if (rol == 'DESPACHADOR') ...[
            ElevatedButton.icon(
              icon: const Icon(Icons.dashboard_outlined),
              label: const Text('Panel de despacho'),
              onPressed: () => _irConPedidoService(context, const PanelDespachadorScreen())),
          ],

          // CONDUCTOR — Sprint 2
          if (rol == 'CONDUCTOR') ...[
            ElevatedButton.icon(
              icon: const Icon(Icons.local_shipping_outlined),
              label: const Text('Mis entregas'),
              onPressed: () => _irConPedidoService(context, const PedidosConductorScreen())),
          ],

          // CLIENTE — Sprint 2
          if (rol == 'CLIENTE') ...[
            ElevatedButton.icon(
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Mis pedidos'),
              onPressed: () => _irConPedidoService(context, const MisPedidosScreen())),
          ],
        ]),
      ),
    );
  }
}
