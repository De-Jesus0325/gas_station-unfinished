import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/mock_data.dart';
import '../../providers/app_state.dart';
import '../../utils/app_colors.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _index = 0;

  final _screens = const [
    _Dashboard(),
    _ManageStations(),
    _ManageOrders(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.local_gas_station_outlined),
              selectedIcon: Icon(Icons.local_gas_station),
              label: 'Gasolineras'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Órdenes'),
        ],
      ),
    );
  }
}

// ─── Dashboard ───────────────────────────────────────────────────────────────

class _Dashboard extends StatelessWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;
    final pending =
        state.orders.where((o) => o.status == 'pending').length;
    final completed =
        state.orders.where((o) => o.status == 'completed').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration:
                    const BoxDecoration(gradient: primaryGradient),
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Panel de Administración',
                        style: TextStyle(
                            color: Colors.white70, fontSize: 13)),
                    Text('Hola, ${user.name.split(' ').first} 👋',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () => state.logout(),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Stats
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.6,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _StatTile('Gasolineras',
                        '${state.stations.length}',
                        Icons.local_gas_station,
                        AppColors.primary),
                    _StatTile('Abiertas',
                        '${state.stations.where((s) => s.isOpen).length}',
                        Icons.check_circle,
                        AppColors.success),
                    _StatTile('Órdenes Pendientes', '$pending',
                        Icons.hourglass_empty, AppColors.warning),
                    _StatTile('Completadas', '$completed',
                        Icons.done_all, AppColors.accent),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Estado de Gasolineras',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 12),
                ...state.stations.map(
                  (s) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    child: ListTile(
                      leading: Icon(Icons.local_gas_station,
                          color: s.isOpen
                              ? AppColors.success
                              : Colors.grey),
                      title: Text(s.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold)),
                      subtitle: Text(s.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12)),
                      trailing: Switch(
                        value: s.isOpen,
                        thumbColor: WidgetStateProperty.resolveWith(
                            (st) => st.contains(WidgetState.selected)
                                ? AppColors.success
                                : Colors.grey),
                        trackColor: WidgetStateProperty.resolveWith(
                            (st) => st.contains(WidgetState.selected)
                                ? AppColors.success.withValues(alpha: 0.3)
                                : Colors.grey.withValues(alpha: 0.3)),
                        onChanged: (_) =>
                            state.toggleStation(s.id),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatTile(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) => Card(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(value,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      color: color)),
              Text(label,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      );
}

// ─── Manage Stations ─────────────────────────────────────────────────────────

class _ManageStations extends StatelessWidget {
  const _ManageStations();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Gestionar Gasolineras'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.stations.length,
        itemBuilder: (ctx, i) {
          final s = state.stations[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            child: ExpansionTile(
              leading: Icon(Icons.local_gas_station,
                  color: s.isOpen ? AppColors.success : Colors.grey),
              title: Text(s.name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(s.address,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Combustibles',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...s.fuels.map(
                        (f) => ListTile(
                          dense: true,
                          leading: Icon(Icons.local_gas_station,
                              color: f.color, size: 18),
                          title: Text(f.type),
                          trailing: Text(
                              '\$${f.pricePerLiter.toStringAsFixed(2)}/L',
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold)),
                          onTap: () => _editPrice(context, f),
                        ),
                      ),
                      const Divider(),
                      const Text('Productos',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      ...s.products.map(
                        (p) => ListTile(
                          dense: true,
                          leading: const Icon(Icons.shopping_bag_outlined,
                              size: 18),
                          title: Text(p.name),
                          trailing: Text('\$${p.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _editPrice(BuildContext context, MockFuel fuel) {
    final ctrl =
        TextEditingController(text: fuel.pricePerLiter.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Precio - ${fuel.type}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
              labelText: 'Precio por litro', prefixText: '\$'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Precio actualizado: \$${ctrl.text}/L (prototipo)'),
                    backgroundColor: AppColors.success,
                  ),
                );
                Navigator.pop(context);
              },
              child: const Text('Guardar')),
        ],
      ),
    );
  }
}

// ─── Manage Orders ───────────────────────────────────────────────────────────

class _ManageOrders extends StatefulWidget {
  const _ManageOrders();

  @override
  State<_ManageOrders> createState() => _ManageOrdersState();
}

class _ManageOrdersState extends State<_ManageOrders>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Gestionar Órdenes'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'Pendientes'),
            Tab(text: 'Activas'),
            Tab(text: 'Historial'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _OrdersList(filter: ['pending']),
          _OrdersList(filter: ['authorized']),
          _OrdersList(filter: ['completed', 'cancelled']),
        ],
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  final List<String> filter;
  const _OrdersList({required this.filter});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final orders =
        state.orders.where((o) => filter.contains(o.status)).toList();

    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text('No hay órdenes',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (ctx, i) =>
          _AdminOrderCard(order: orders[i], state: state),
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  final MockOrder order;
  final AppState state;
  const _AdminOrderCard({required this.order, required this.state});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM hh:mm a');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('#${order.id}',
                          style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                      Text(order.stationName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15)),
                    ],
                  ),
                ),
                Text('\$${order.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                    order.isFuel
                        ? Icons.local_gas_station
                        : Icons.shopping_bag_outlined,
                    size: 14,
                    color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                    order.isFuel
                        ? 'Combustible · Bomba #${order.pumpNumber ?? "-"}'
                        : 'Productos',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
                const Spacer(),
                Text(fmt.format(order.date),
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),

            if (order.status == 'pending') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          state.updateOrderStatus(order.id, 'cancelled'),
                      style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.error)),
                      child: const Text('Rechazar',
                          style: TextStyle(color: AppColors.error)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          state.updateOrderStatus(order.id, 'authorized'),
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.success),
                      child: const Text('Autorizar'),
                    ),
                  ),
                ],
              ),
            ],

            if (order.status == 'authorized') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      state.updateOrderStatus(order.id, 'completed'),
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary),
                  child: const Text('Marcar completado'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
