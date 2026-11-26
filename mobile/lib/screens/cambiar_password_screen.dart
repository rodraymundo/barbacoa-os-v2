import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';

class CambiarPasswordScreen extends StatefulWidget {
  const CambiarPasswordScreen({super.key});

  @override
  State<CambiarPasswordScreen> createState() => _CambiarPasswordScreenState();
}

class _CambiarPasswordScreenState extends State<CambiarPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _actual = TextEditingController();
  final _nueva = TextEditingController();
  final _confirmar = TextEditingController();
  bool _ocultar = true;
  bool _enviando = false;
  String? _error;

  @override
  void dispose() {
    _actual.dispose();
    _nueva.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final api = context.read<ApiService>();
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await api.cambiarPassword(_actual.text, _nueva.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contraseña actualizada')));
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo cambiar la contraseña');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  InputDecoration _decoracion(String etiqueta) => InputDecoration(
        prefixIcon: const Icon(Icons.lock),
        labelText: etiqueta,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(_ocultar ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _ocultar = !_ocultar),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cambiar contraseña')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Form(
            key: _formKey,
            child: Column(children: [
              TextFormField(
                controller: _actual,
                obscureText: _ocultar,
                decoration: _decoracion('Contraseña actual'),
                validator: (v) => (v == null || v.isEmpty) ? 'Escribe tu contraseña actual' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nueva,
                obscureText: _ocultar,
                decoration: _decoracion('Nueva contraseña'),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Escribe la nueva contraseña';
                  if (v.length < 8) return 'Debe tener al menos 8 caracteres';
                  if (v == _actual.text) return 'Debe ser distinta a la actual';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _confirmar,
                obscureText: _ocultar,
                decoration: _decoracion('Confirmar nueva contraseña'),
                validator: (v) => v != _nueva.text ? 'Las contraseñas no coinciden' : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _enviando ? null : _guardar,
                  child: _enviando
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Guardar contraseña'),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
