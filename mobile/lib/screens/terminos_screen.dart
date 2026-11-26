import 'package:flutter/material.dart';

import '../terminos.dart';

class TerminosScreen extends StatelessWidget {
  const TerminosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Términos y condiciones')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(terminosTitulo, style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Barbacoa OS - Acceso móvil', style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 16),
          for (final (titulo, texto) in terminosSecciones) ...[
            Text(titulo, style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(texto, style: const TextStyle(height: 1.4)),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}
