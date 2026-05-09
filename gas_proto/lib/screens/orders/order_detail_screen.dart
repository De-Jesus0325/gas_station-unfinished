import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../../models/mock_data.dart';
import '../../providers/app_state.dart';
import '../../utils/app_colors.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final order = state.orders.firstWhere(
      (o) => o.id == orderId,
      orElse: () => state.orders.first,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detalle de Orden'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatusCard(order: order),
          const SizedBox(height: 16),

          // QR for fuel orders
          if (order.isFuel && order.isPending) ...[
            _QRCard(order: order),
            const SizedBox(height: 16),
          ],

          // Pickup code for products
          if (!order.isFuel && order.pickupCode != null) ...[
            _PickupCard(code: order.pickupCode!),
            const SizedBox(height: 16),
          ],

          _DetailsCard(order: order),
          const SizedBox(height: 16),
          _ItemsCard(order: order),
          const SizedBox(height: 16),

          if (order.isPending)
            OutlinedButton.icon(
              icon: const Icon(Icons.cancel_outlined,
                  color: AppColors.error),
              label: const Text('Cancelar orden',
                  style: TextStyle(color: AppColors.error)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _cancel(context, state),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _cancel(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Cancelar orden?'),
        content: const Text('¿Deseas cancelar esta orden?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('No')),
          FilledButton(
            onPressed: () {
              state.updateOrderStatus(orderId, 'cancelled');
              Navigator.pop(context);
            },
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );
  }
}

// ─── Sub widgets ─────────────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  final MockOrder order;
  const _StatusCard({required this.order});

  Color get _color {
    switch (order.status) {
      case 'pending':
        return AppColors.statusPending;
      case 'authorized':
        return AppColors.statusActive;
      case 'completed':
        return AppColors.statusCompleted;
      case 'cancelled':
        return AppColors.statusCancelled;
      default:
        return Colors.grey;
    }
  }

  String get _label {
    switch (order.status) {
      case 'pending':
        return 'Pendiente';
      case 'authorized':
        return 'Autorizado';
      case 'completed':
        return 'Completado';
      case 'cancelled':
        return 'Cancelado';
      default:
        return order.status;
    }
  }

  IconData get _icon {
    switch (order.status) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'authorized':
        return Icons.check_circle_outline;
      case 'completed':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) => Card(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(_icon, color: _color, size: 40),
              ),
              const SizedBox(height: 12),
              Text(_label,
                  style: TextStyle(
                      color: _color,
                      fontWeight: FontWeight.bold,
                      fontSize: 20)),
              const SizedBox(height: 4),
              Text('Orden #${order.id}',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 4),
              Text(order.stationName,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      );
}

class _QRCard extends StatelessWidget {
  final MockOrder order;
  const _QRCard({required this.order});

  @override
  Widget build(BuildContext context) => Card(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text('Código QR - Bomba',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text('Bomba #${order.pumpNumber ?? "-"}',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              QrImageView(
                data: order.id,
                version: QrVersions.auto,
                size: 180,
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 8),
              const Text(
                  'Muéstrale este código al operador',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
            ],
          ),
        ),
      );
}

class _PickupCard extends StatelessWidget {
  final String code;
  const _PickupCard({required this.code});

  @override
  Widget build(BuildContext context) => Card(
        color: AppColors.accent.withValues(alpha: 0.05),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
                color: AppColors.accent.withValues(alpha: 0.3))),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text('Código de recogida',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              Text(code,
                  style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 8,
                      color: AppColors.accent)),
              const SizedBox(height: 8),
              const Text('Presenta este código en caja',
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
            ],
          ),
        ),
      );
}

class _DetailsCard extends StatelessWidget {
  final MockOrder order;
  const _DetailsCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy hh:mm a');
    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Detalles',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            _row('Tipo', order.isFuel ? 'Combustible' : 'Productos'),
            if (order.fuelType != null)
              _row('Combustible', order.fuelType!),
            if (order.pumpNumber != null)
              _row('Bomba', '#${order.pumpNumber}'),
            _row('Total', '\$${order.total.toStringAsFixed(2)}',
                bold: true),
            _row('Fecha', fmt.format(order.date)),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary)),
            Text(value,
                style: TextStyle(
                    fontWeight:
                        bold ? FontWeight.bold : FontWeight.w500,
                    fontSize: bold ? 18 : 14,
                    color: bold
                        ? AppColors.primary
                        : AppColors.textPrimary)),
          ],
        ),
      );
}

class _ItemsCard extends StatelessWidget {
  final MockOrder order;
  const _ItemsCard({required this.order});

  @override
  Widget build(BuildContext context) => Card(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ítems',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.fiber_manual_record,
                          size: 8,
                          color: AppColors.textSecondary),
                      const SizedBox(width: 8),
                      Text(item,
                          style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
