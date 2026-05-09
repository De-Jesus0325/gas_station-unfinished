import 'package:flutter/foundation.dart';
import '../models/mock_data.dart';

class AppState extends ChangeNotifier {
  MockUser? _currentUser;
  List<MockStation> _stations = MockData.stations;
  List<MockOrder> _orders = List.from(MockData.orders);
  List<MockNotification> _notifications = List.from(MockData.notifications);

  MockUser? get currentUser => _currentUser;
  List<MockStation> get stations => _stations;
  List<MockOrder> get orders => _orders;
  List<MockNotification> get notifications => _notifications;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  int get unreadCount => _notifications.where((n) => !n.read).length;

  void loginAs(MockUser user) {
    _currentUser = user;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void addOrder(MockOrder order) {
    _orders.insert(0, order);
    _notifications.insert(
      0,
      MockNotification(
        id: 'n${DateTime.now().millisecondsSinceEpoch}',
        title: 'Nueva orden creada 📋',
        message:
            'Tu orden en ${order.stationName} fue recibida y está pendiente de autorización.',
        read: false,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      final old = _orders[idx];
      _orders[idx] = MockOrder(
        id: old.id,
        stationName: old.stationName,
        type: old.type,
        status: newStatus,
        total: old.total,
        date: old.date,
        pumpNumber: old.pumpNumber,
        pickupCode: old.pickupCode,
        fuelType: old.fuelType,
        items: old.items,
      );

      if (newStatus == 'authorized') {
        _notifications.insert(
          0,
          MockNotification(
            id: 'n${DateTime.now().millisecondsSinceEpoch}',
            title: 'Orden autorizada ✅',
            message:
                'Tu orden en ${old.stationName} ha sido autorizada por \$${old.total.toStringAsFixed(2)}.',
            read: false,
            date: DateTime.now(),
          ),
        );
      } else if (newStatus == 'completed') {
        _notifications.insert(
          0,
          MockNotification(
            id: 'n${DateTime.now().millisecondsSinceEpoch}',
            title: 'Orden completada 🎉',
            message: 'Tu orden en ${old.stationName} ha sido completada.',
            read: false,
            date: DateTime.now(),
          ),
        );
      }
      notifyListeners();
    }
  }

  void toggleStation(String stationId) {
    final idx = _stations.indexWhere((s) => s.id == stationId);
    if (idx != -1) {
      final old = _stations[idx];
      _stations[idx] = MockStation(
        id: old.id,
        name: old.name,
        address: old.address,
        isOpen: !old.isOpen,
        services: old.services,
        fuels: old.fuels,
        products: old.products,
      );
      notifyListeners();
    }
  }

  void markAllRead() {
    for (final n in _notifications) {
      n.read = true;
    }
    notifyListeners();
  }

  void markRead(String id) {
    final n = _notifications.firstWhere((n) => n.id == id, orElse: () => _notifications.first);
    n.read = true;
    notifyListeners();
  }

  String generateOrderId() {
    return 'ORD${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
  }
}
