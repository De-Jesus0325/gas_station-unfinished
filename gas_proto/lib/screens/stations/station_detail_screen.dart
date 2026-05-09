import 'package:flutter/material.dart';
import '../../models/mock_data.dart';
import '../../utils/app_colors.dart';
import '../orders/new_order_screen.dart';

class StationDetailScreen extends StatefulWidget {
  final MockStation station;
  const StationDetailScreen({super.key, required this.station});

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          SliverAppBar(
            expandedHeight: 210,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: primaryGradient),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    const Icon(Icons.local_gas_station,
                        size: 52, color: Colors.white70),
                    const SizedBox(height: 8),
                    Text(s.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(s.address,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: s.isOpen
                            ? Colors.green.shade400
                            : Colors.red.shade400,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(s.isOpen ? '● Abierta' : '● Cerrada',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabs,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              tabs: const [
                Tab(icon: Icon(Icons.local_gas_station), text: 'Combustibles'),
                Tab(
                    icon: Icon(Icons.shopping_bag_outlined),
                    text: 'Productos'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _FuelTab(station: s),
            _ProductsTab(station: s),
          ],
        ),
      ),
    );
  }
}

// ─── Fuel Tab ────────────────────────────────────────────────────────────────

class _FuelTab extends StatelessWidget {
  final MockStation station;
  const _FuelTab({required this.station});

  @override
  Widget build(BuildContext context) {
    final fuels = station.fuels;
    if (fuels.isEmpty) {
      return const Center(
          child: Text('No hay combustibles disponibles'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: fuels.length,
      itemBuilder: (ctx, i) {
        final f = fuels[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: f.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.local_gas_station, color: f.color),
            ),
            title: Text(f.type,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(f.available ? 'Disponible' : 'No disponible',
                style: TextStyle(
                    color: f.available ? AppColors.success : Colors.red)),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('\$${f.pricePerLiter.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: AppColors.primary)),
                const Text('/ litro',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
            onTap: f.available
                ? () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NewOrderScreen(
                          station: station,
                          purchaseType: 'fuel',
                          selectedFuel: f,
                        ),
                      ),
                    )
                : null,
          ),
        );
      },
    );
  }
}

// ─── Products Tab ─────────────────────────────────────────────────────────────

class _ProductsTab extends StatefulWidget {
  final MockStation station;
  const _ProductsTab({required this.station});

  @override
  State<_ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<_ProductsTab> {
  final Map<String, int> _cart = {};

  double get _total => _cart.entries.fold(0.0, (s, e) {
        final p = widget.station.products
            .firstWhere((p) => p.id == e.key);
        return s + p.price * e.value;
      });

  int get _count => _cart.values.fold(0, (s, v) => s + v);

  @override
  Widget build(BuildContext context) {
    final products = widget.station.products;
    if (products.isEmpty) {
      return const Center(child: Text('No hay productos disponibles'));
    }
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (ctx, i) {
              final p = products[i];
              final qty = _cart[p.id] ?? 0;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color:
                              AppColors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.shopping_bag_outlined,
                            color: AppColors.accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            Text(p.category,
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12)),
                            Text('\$${p.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (qty > 0) ...[
                            IconButton(
                              icon:
                                  const Icon(Icons.remove_circle_outline),
                              padding: EdgeInsets.zero,
                              onPressed: () => setState(() {
                                if (qty == 1) {
                                  _cart.remove(p.id);
                                } else {
                                  _cart[p.id] = qty - 1;
                                }
                              }),
                            ),
                            Text('$qty',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                          ],
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline,
                                color: AppColors.primary),
                            padding: EdgeInsets.zero,
                            onPressed: p.stock > qty
                                ? () => setState(
                                    () => _cart[p.id] = qty + 1)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (_count > 0)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, -2))
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$_count ítem(s)',
                            style: const TextStyle(
                                color: AppColors.textSecondary)),
                        Text('\$${_total.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                                color: AppColors.primary)),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    icon: const Icon(Icons.shopping_cart_checkout),
                    label: const Text('Ordenar'),
                    style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12)),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NewOrderScreen(
                          station: widget.station,
                          purchaseType: 'products',
                          cart: _cart,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
