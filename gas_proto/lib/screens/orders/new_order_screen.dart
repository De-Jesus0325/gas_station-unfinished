import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/mock_data.dart';
import '../../providers/app_state.dart';
import '../../utils/app_colors.dart';
import 'order_detail_screen.dart';

class NewOrderScreen extends StatefulWidget {
  final MockStation station;
  final String purchaseType;
  final MockFuel? selectedFuel;
  final Map<String, int>? cart;

  const NewOrderScreen({
    super.key,
    required this.station,
    required this.purchaseType,
    this.selectedFuel,
    this.cart,
  });

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  String _pricingMode = 'amount';
  final _amountCtrl = TextEditingController();
  final _litersCtrl = TextEditingController();
  final _pumpCtrl = TextEditingController();
  String _paymentMethod = 'ATH Móvil';
  bool _loading = false;

  bool get isFuel => widget.purchaseType == 'fuel';

  double get _estimatedLiters {
    if (widget.selectedFuel == null) return 0;
    if (_pricingMode == 'amount') {
      return (double.tryParse(_amountCtrl.text) ?? 0) /
          widget.selectedFuel!.pricePerLiter;
    }
    return double.tryParse(_litersCtrl.text) ?? 0;
  }

  double get _estimatedAmount {
    if (widget.selectedFuel == null) return 0;
    if (_pricingMode == 'liters') {
      return (double.tryParse(_litersCtrl.text) ?? 0) *
          widget.selectedFuel!.pricePerLiter;
    }
    return double.tryParse(_amountCtrl.text) ?? 0;
  }

  double get _productTotal {
    if (widget.cart == null) return 0;
    return widget.cart!.entries.fold(0.0, (sum, e) {
      final p =
          widget.station.products.firstWhere((p) => p.id == e.key);
      return sum + (p.price * e.value);
    });
  }

  Future<void> _confirmOrder() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 600));

    final state = context.read<AppState>();
    final orderId = state.generateOrderId();
    final pump = int.tryParse(_pumpCtrl.text);

    List<String> items = [];
    double total = 0;
    String? pickupCode;

    if (isFuel) {
      total = _pricingMode == 'full' ? 60.00 : _estimatedAmount;
      items = [
        '${widget.selectedFuel!.type} - ${_estimatedLiters.toStringAsFixed(1)}L'
      ];
    } else {
      total = _productTotal;
      pickupCode =
          orderId.substring(orderId.length - 6).toUpperCase();
      for (final e in widget.cart!.entries) {
        final p =
            widget.station.products.firstWhere((p) => p.id == e.key);
        items.add('${p.name} x${e.value}');
      }
    }

    final order = MockOrder(
      id: orderId,
      stationName: widget.station.name,
      type: widget.purchaseType,
      status: 'pending',
      total: total,
      date: DateTime.now(),
      pumpNumber: isFuel ? (pump ?? 1) : null,
      pickupCode: pickupCode,
      fuelType: widget.selectedFuel?.type,
      items: items,
    );

    state.addOrder(order);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => OrderDetailScreen(orderId: orderId)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isFuel ? 'Ordenar Combustible' : 'Confirmar Pedido'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Station info
          _InfoCard(
            icon: Icons.store,
            title: widget.station.name,
            subtitle: isFuel
                ? widget.selectedFuel?.type ?? ''
                : '${widget.cart?.length ?? 0} producto(s)',
          ),
          const SizedBox(height: 16),

          if (isFuel) ...[
            const _SectionTitle('Modalidad de carga'),
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('Por monto (\$)'),
                    value: 'amount',
                    groupValue: _pricingMode,
                    onChanged: (v) =>
                        setState(() => _pricingMode = v!),
                  ),
                  RadioListTile<String>(
                    title: const Text('Por litros'),
                    value: 'liters',
                    groupValue: _pricingMode,
                    onChanged: (v) =>
                        setState(() => _pricingMode = v!),
                  ),
                  RadioListTile<String>(
                    title: const Text('Llenar tanque'),
                    value: 'full',
                    groupValue: _pricingMode,
                    onChanged: (v) =>
                        setState(() => _pricingMode = v!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (_pricingMode == 'amount') ...[
              const _SectionTitle('Monto a cargar'),
              _InputField(
                controller: _amountCtrl,
                label: 'Monto (\$)',
                icon: Icons.attach_money,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
              ),
            ] else if (_pricingMode == 'liters') ...[
              const _SectionTitle('Litros a cargar'),
              _InputField(
                controller: _litersCtrl,
                label: 'Litros',
                icon: Icons.water_drop_outlined,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
              ),
            ],

            const SizedBox(height: 16),
            const _SectionTitle('Número de bomba'),
            _InputField(
              controller: _pumpCtrl,
              label: 'Bomba #',
              icon: Icons.ev_station,
              keyboardType: TextInputType.number,
            ),

            if (_estimatedAmount > 0 &&
                _pricingMode != 'full') ...[
              const SizedBox(height: 16),
              Card(
                color: AppColors.primary.withValues(alpha: 0.05),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _SummaryRow(
                          'Precio/litro',
                          '\$${widget.selectedFuel!.pricePerLiter.toStringAsFixed(2)}'),
                      _SummaryRow('Litros estimados',
                          '${_estimatedLiters.toStringAsFixed(2)} L'),
                      const Divider(),
                      _SummaryRow(
                          'Total',
                          '\$${_estimatedAmount.toStringAsFixed(2)}',
                          bold: true),
                    ],
                  ),
                ),
              ),
            ],
          ] else ...[
            const _SectionTitle('Resumen del pedido'),
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ...widget.cart!.entries.map((e) {
                      final p = widget.station.products
                          .firstWhere((p) => p.id == e.key);
                      return _SummaryRow('${p.name} x${e.value}',
                          '\$${(p.price * e.value).toStringAsFixed(2)}');
                    }),
                    const Divider(),
                    _SummaryRow('Total',
                        '\$${_productTotal.toStringAsFixed(2)}',
                        bold: true),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
          const _SectionTitle('Método de pago'),
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                _payOption('ATH Móvil', Icons.phone_android),
                _payOption('Tarjeta de crédito/débito', Icons.credit_card),
                _payOption('Efectivo', Icons.money),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        color: Colors.white,
        child: FilledButton(
          onPressed: _loading ? null : _confirmOrder,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
              : const Text('Confirmar Orden',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _payOption(String method, IconData icon) =>
      RadioListTile<String>(
        title: Text(method),
        secondary: Icon(icon),
        value: method,
        groupValue: _paymentMethod,
        onChanged: (v) => setState(() => _paymentMethod = v!),
      );
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _InfoCard(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Card(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(subtitle),
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 4),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppColors.textPrimary)),
      );
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final void Function(String)? onChanged;

  const _InputField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
      );
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _SummaryRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    color: bold
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    fontWeight:
                        bold ? FontWeight.bold : FontWeight.normal)),
            Text(value,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.bold : FontWeight.w500,
                    fontSize: bold ? 18 : 14,
                    color: bold
                        ? AppColors.primary
                        : AppColors.textPrimary)),
          ],
        ),
      );
}
