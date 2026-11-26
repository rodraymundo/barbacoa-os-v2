import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'historial_screen.dart';
import 'soporte_screen.dart';
import 'cambiar_password_screen.dart';
import 'terminos_screen.dart';

import '../providers/auth_provider.dart';
import '../models/models.dart';
import '../providers/order_provider.dart';
import 'order_screen.dart';
import 'scanner_screen.dart';

/// Diseño Americano: AppBar arriba, BottomAppBar abajo, FAB central para el escaner.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<OrderProvider>().cargarMis();
    });
    // Se refresca solo para que el mesero vea cuando cocina deja lista una orden.
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted && _tab == 0) context.read<OrderProvider>().cargarMis(silencioso: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _escanear() async {
    final codigo = await Navigator.push<String>(
        context, MaterialPageRoute(builder: (_) => const ScannerScreen()));
    if (codigo == null || !mounted) return;
    final orden = context.read<OrderProvider>();
    final ok = await orden.abrirDesdeQr(codigo);
    if (!mounted) return;
    if (ok) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderScreen()));
      if (mounted) orden.cargarMis(silencioso: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(orden.error ?? 'No se pudo abrir la orden')));
    }
  }

  Future<void> _abrir(Pedido p) async {
    final orden = context.read<OrderProvider>();
    final ok = await orden.abrirExistente(p);
    if (!mounted) return;
    if (ok) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderScreen()));
      if (mounted) orden.cargarMis(silencioso: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(orden.error ?? 'No se pudo abrir la orden')));
    }
  }

  Future<void> _salir() async {
    context.read<OrderProvider>().limpiar();
    await context.read<AuthProvider>().cerrarSesion();
  }

  @override
  Widget build(BuildContext context) {
    final cargando = context.watch<OrderProvider>().cargando;
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Dashboard - Mesero' : 'Perfil'),
        actions: [IconButton(onPressed: _salir, icon: const Icon(Icons.logout), tooltip: 'Cerrar sesión')],
        bottom: cargando ? const PreferredSize(preferredSize: Size.fromHeight(3), child: LinearProgressIndicator()) : null,
      ),
      body: _tab == 0 ? _OrdenesTab(onAbrir: _abrir, onEscanear: _escanear) : const _PerfilTab(),
      floatingActionButton: FloatingActionButton(
        onPressed: _escanear,
        tooltip: 'Escanear QR de la mesa',
        child: const Icon(Icons.qr_code_scanner),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          children: [
            Expanded(child: _NavItem(icon: Icons.receipt_long, label: 'Órdenes', activo: _tab == 0, onTap: () => setState(() => _tab = 0))),
            const SizedBox(width: 64),
            Expanded(child: _NavItem(icon: Icons.person, label: 'Perfil', activo: _tab == 1, onTap: () => setState(() => _tab = 1))),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool activo;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.activo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = activo ? Theme.of(context).colorScheme.primary : Colors.black45;
    return InkWell(
      onTap: onTap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color),
        Text(label, style: TextStyle(fontSize: 11, color: color)),
      ]),
    );
  }
}

class _OrdenesTab extends StatelessWidget {
  final void Function(Pedido) onAbrir;
  final VoidCallback onEscanear;
  const _OrdenesTab({required this.onAbrir, required this.onEscanear});

  static bool _activo(Pedido p) => p.estado != 'ENTREGADO' && p.estado != 'CANCELADO';

  static Color _color(String estado) {
    switch (estado) {
      case 'LISTO':
        return Colors.green.shade200;
      case 'EN_PREPARACION':
        return Colors.orange.shade200;
      case 'PENDIENTE':
        return Colors.amber.shade200;
      case 'ENTREGADO':
        return Colors.blueGrey.shade100;
      case 'CANCELADO':
        return Colors.red.shade100;
      default:
        return Colors.grey.shade300;
    }
  }

  @override
  Widget build(BuildContext context) {
    final orden = context.watch<OrderProvider>();
    final todos = orden.misPedidos;
    final ahora = DateTime.now();
    bool esHoy(Pedido p) => p.fecha.year == ahora.year && p.fecha.month == ahora.month && p.fecha.day == ahora.day;
    final activas = todos.where(_activo).toList();
    final hoy = todos.where((p) => esHoy(p) && p.estado != 'CANCELADO').toList();
    final entregadasHoy = todos.where((p) => esHoy(p) && p.estado == 'ENTREGADO').toList();
    final totalHoy = hoy.fold<double>(0, (suma, p) => suma + p.total);
    final listas = activas.where((p) => p.listo).length;
    final tema = Theme.of(context);

    Widget tarjeta(Pedido p) => Card(
          margin: const EdgeInsets.symmetric(vertical: 5),
          child: ListTile(
            onTap: _activo(p) ? () => onAbrir(p) : null,
            leading: CircleAvatar(
              backgroundColor: tema.colorScheme.primary,
              foregroundColor: Colors.white,
              child: Text('${p.mesaNumero}'),
            ),
            title: Text('Mesa ${p.mesaNumero} · \$${p.total.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${p.items.fold<int>(0, (n, i) => n + i.cantidad)} productos · ${formatoFecha(p.fecha)}'),
            trailing: Chip(
              label: Text(p.estadoTexto, style: const TextStyle(fontSize: 11)),
              backgroundColor: _color(p.estado),
              visualDensity: VisualDensity.compact,
            ),
          ),
        );

    return RefreshIndicator(
      onRefresh: () => orden.cargarMis(silencioso: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
        children: [
          Row(children: [
            Expanded(child: _Resumen(icono: Icons.receipt_long, titulo: 'Órdenes de hoy', valor: '${hoy.length}')),
            const SizedBox(width: 10),
            Expanded(child: _Resumen(icono: Icons.payments_outlined, titulo: 'Vendido hoy', valor: '\$${totalHoy.toStringAsFixed(2)}')),
          ]),
          if (listas > 0) ...[
            const SizedBox(height: 10),
            Card(
              color: Colors.green.shade50,
              child: ListTile(
                leading: const Icon(Icons.notifications_active, color: Colors.green),
                title: Text(listas == 1 ? '1 orden lista para entregar' : '$listas órdenes listas para entregar'),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text('Órdenes activas', style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          if (orden.cargandoMis && todos.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
          else if (orden.errorMis != null && todos.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.wifi_off),
                title: Text(orden.errorMis!),
                trailing: TextButton(onPressed: () => orden.cargarMis(), child: const Text('Reintentar')),
              ),
            )
          else if (activas.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  Icon(Icons.table_restaurant, size: 40, color: tema.colorScheme.primary),
                  const SizedBox(height: 8),
                  const Text('No tienes órdenes activas', style: TextStyle(color: Colors.black54)),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: tema.colorScheme.secondary, foregroundColor: Colors.black87),
                    onPressed: onEscanear,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Escanear mesa'),
                  ),
                ]),
              ),
            )
          else
            for (final p in activas) tarjeta(p),
          if (entregadasHoy.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Entregadas hoy', style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            for (final p in entregadasHoy.take(5)) tarjeta(p),
          ],
          const SizedBox(height: 14),
          const Text('Toca el botón central para escanear el QR de una mesa. Desliza hacia abajo para actualizar.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.black45, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;
  const _Resumen({required this.icono, required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icono, color: tema.colorScheme.primary),
          const SizedBox(height: 6),
          Text(valor, style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          Text(titulo, style: const TextStyle(color: Colors.black54, fontSize: 12)),
        ]),
      ),
    );
  }
}

class _PerfilTab extends StatelessWidget {
  const _PerfilTab();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final nombre = auth.nombre ?? 'Mesero';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 10),
        const Center(child: CircleAvatar(radius: 40, child: Icon(Icons.person, size: 42))),
        const SizedBox(height: 12),
        Center(child: Text(nombre, style: Theme.of(context).textTheme.titleLarge)),
        if (auth.usuario != null)
          Center(child: Text('@${auth.usuario}', style: const TextStyle(color: Colors.black54))),
        const Center(child: Text('Rol: Mesero', style: TextStyle(color: Colors.black54))),
        const SizedBox(height: 24),
        Card(
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Historial de pedidos'),
              subtitle: const Text('Las órdenes que has tomado'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistorialScreen())),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.support_agent),
              title: const Text('Soporte técnico'),
              subtitle: const Text('Reporta un problema y revisa las respuestas'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SoporteScreen())),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.lock_reset),
              title: const Text('Cambiar contraseña'),
              subtitle: const Text('Actualiza la contraseña de tu cuenta'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CambiarPasswordScreen())),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Términos y condiciones'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TerminosScreen())),
            ),
          ]),
        ),
      ],
    );
  }
}