import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/usuario_model.dart';
import '../services/usuario_service.dart';
import '../config/app_theme.dart';
import 'registro_usuario_screen.dart';
import 'editar_usuario_screen.dart';

// HU-001: Pantalla de listado, búsqueda y gestión de usuarios
class ListaUsuariosScreen extends StatefulWidget {
  const ListaUsuariosScreen({super.key});
  @override State<ListaUsuariosScreen> createState() => _State();
}

class _State extends State<ListaUsuariosScreen> {
  final _busqueda = TextEditingController();
  String _rolFiltro = 'TODOS';

  @override
  void initState() {
    super.initState();
    // HU-001: Cargar lista inicial sin filtros
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  void _cargar() => context.read<UsuarioService>().listar(
    nombre: _busqueda.text, rol: _rolFiltro == 'TODOS' ? null : _rolFiltro);

  // HU-003 TA-009: Confirmar antes de cambiar estado del usuario
  Future<void> _confirmarEstado(UsuarioModel u) async {
    final ok = await showDialog<bool>(context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar acción'),
        content: Text(u.activo ? '¿Desactivar a ${u.nombreCompleto}?' : '¿Activar a ${u.nombreCompleto}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true),
            child: Text(u.activo ? 'Desactivar' : 'Activar')),
        ]));
    if (ok == true && mounted) {
      // TA-010: Ejecutar cambio de estado y reflejar en la lista
      await context.read<UsuarioService>().cambiarEstado(u.id);
    }
  }

  @override
  void dispose() { _busqueda.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<UsuarioService>();
    final roles = ['TODOS', ...rolLabels.keys];
    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios'), actions: [
        IconButton(icon: const Icon(Icons.person_add), tooltip: 'Registrar usuario',
          onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistroUsuarioScreen())); _cargar(); })
      ]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12),
          child: TextField(controller: _busqueda, decoration: const InputDecoration(
            hintText: 'Buscar por nombre...', prefixIcon: Icon(Icons.search)),
            onSubmitted: (_) => _cargar())),
        SizedBox(height: 36, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
          children: roles.map((r) => Padding(padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(label: Text(rolLabels[r] ?? r), selected: _rolFiltro == r,
              onSelected: (_) { setState(() => _rolFiltro = r); _cargar(); }))).toList())),
        if (svc.cargando) const LinearProgressIndicator(),
        Expanded(child: ListView.builder(padding: const EdgeInsets.all(8),
          itemCount: svc.usuarios.length, itemBuilder: (_, i) => _TarjetaUsuario(
            usuario: svc.usuarios[i], onEditar: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => EditarUsuarioScreen(usuario: svc.usuarios[i])));
              _cargar();
            }, onCambiarEstado: () => _confirmarEstado(svc.usuarios[i])))),
      ]),
    );
  }
}

class _TarjetaUsuario extends StatelessWidget {
  final UsuarioModel usuario; final VoidCallback onEditar; final VoidCallback onCambiarEstado;
  const _TarjetaUsuario({required this.usuario, required this.onEditar, required this.onCambiarEstado});
  static const _rc = {'ADMINISTRADOR': Color(0xFF7C3AED), 'DESPACHADOR': Color(0xFF2563EB), 'CONDUCTOR': Color(0xFF0D9488), 'CLIENTE': Color(0xFFE87722)};
  @override
  Widget build(BuildContext context) {
    final c = usuario.activo ? (_rc[usuario.rol] ?? AppTheme.primary) : Colors.grey;
    return Card(margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: ListTile(
      leading: CircleAvatar(backgroundColor: c,
        child: Text(usuario.nombre[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      title: Text(usuario.nombreCompleto, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${rolLabels[usuario.rol] ?? usuario.rol}  •  ${usuario.email}', style: TextStyle(fontSize: 12, color: c)),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: onEditar),
        IconButton(icon: Icon(usuario.activo ? Icons.toggle_on_rounded : Icons.toggle_off_rounded, size: 30, color: c), onPressed: onCambiarEstado),
      ])));
  }
}
