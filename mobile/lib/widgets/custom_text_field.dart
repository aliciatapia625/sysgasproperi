import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/usuario_model.dart';

// Widget reutilizable de campo de texto para formularios del Sprint 1
class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final bool obscure;
  final TextInputType keyboard;
  final String? Function(String?)? validator;
  final bool enabled;

  const CustomTextField({super.key, required this.controller, required this.label,
    this.icon, this.obscure = false, this.keyboard = TextInputType.text,
    this.validator, this.enabled = true});

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    enabled: widget.enabled,
    keyboardType: widget.keyboard,
    obscureText: widget.obscure && !_visible,
    validator: widget.validator,
    decoration: InputDecoration(
      labelText: widget.label,
      prefixIcon: widget.icon != null ? Icon(widget.icon, size: 20, color: AppTheme.textSecondary) : null,
      suffixIcon: widget.obscure
        ? IconButton(icon: Icon(_visible ? Icons.visibility_off : Icons.visibility, size: 20, color: AppTheme.textSecondary),
            onPressed: () => setState(() => _visible = !_visible))
        : null,
    ),
  );
}

// Dropdown de roles reutilizable
class RolDropdown extends StatelessWidget {
  final String value;
  final void Function(String?) onChanged;
  final bool enabled;

  const RolDropdown({super.key, required this.value, required this.onChanged, this.enabled = true});

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    value: value,
    onChanged: enabled ? onChanged : null,
    decoration: const InputDecoration(labelText: 'Rol',
      prefixIcon: Icon(Icons.badge_outlined, size: 20, color: AppTheme.textSecondary)),
    validator: (v) => v == null ? 'Selecciona un rol' : null,
    items: rolLabels.entries
        .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
        .toList(),
  );
}
