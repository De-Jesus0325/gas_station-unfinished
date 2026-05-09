import 'package:flutter/material.dart';

// ─── Models ──────────────────────────────────────────────────────────────────

class MockUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;

  const MockUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  bool get isAdmin => role == 'admin';
}

class MockFuel {
  final String id;
  final String type;
  final double pricePerLiter;
  final bool available;
  final Color color;

  const MockFuel({
    required this.id,
    required this.type,
    required this.pricePerLiter,
    required this.available,
    required this.color,
  });
}

class MockProduct {
  final String id;
  final String name;
  final String category;
  final double price;
  final int stock;

  const MockProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
  });
}

class MockStation {
  final String id;
  final String name;
  final String address;
  final bool isOpen;
  final List<String> services;
  final List<MockFuel> fuels;
  final List<MockProduct> products;

  const MockStation({
    required this.id,
    required this.name,
    required this.address,
    required this.isOpen,
    required this.services,
    required this.fuels,
    required this.products,
  });
}

class MockOrder {
  final String id;
  final String stationName;
  final String type;
  final String status;
  final double total;
  final DateTime date;
  final int? pumpNumber;
  final String? pickupCode;
  final String? fuelType;
  final List<String> items;

  const MockOrder({
    required this.id,
    required this.stationName,
    required this.type,
    required this.status,
    required this.total,
    required this.date,
    this.pumpNumber,
    this.pickupCode,
    this.fuelType,
    required this.items,
  });

  bool get isFuel => type == 'fuel';
  bool get isPending => status == 'pending';
  bool get isCompleted => status == 'completed';
}

class MockNotification {
  final String id;
  final String title;
  final String message;
  bool read;
  final DateTime date;

  MockNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.read,
    required this.date,
  });
}

// ─── Sample Data ─────────────────────────────────────────────────────────────

class MockData {
  // Users
  static const MockUser regularUser = MockUser(
    id: 'u1',
    name: 'Carlos Rodríguez',
    email: 'carlos@email.com',
    phone: '787-555-0101',
    role: 'user',
  );

  static const MockUser adminUser = MockUser(
    id: 'u2',
    name: 'Ana García',
    email: 'admin@gasstation.com',
    phone: '787-555-0202',
    role: 'admin',
  );

  // Stations
  static final List<MockStation> stations = [
    MockStation(
      id: 's1',
      name: 'GasStation Mayagüez',
      address: 'Ave. Hostos 123, Mayagüez, PR',
      isOpen: true,
      services: ['Car Wash', 'Tienda', 'ATM'],
      fuels: [
        const MockFuel(
            id: 'f1',
            type: 'Regular',
            pricePerLiter: 0.95,
            available: true,
            color: Color(0xFF43A047)),
        const MockFuel(
            id: 'f2',
            type: 'Super',
            pricePerLiter: 1.10,
            available: true,
            color: Color(0xFF1E88E5)),
        const MockFuel(
            id: 'f3',
            type: 'Diesel',
            pricePerLiter: 1.05,
            available: false,
            color: Color(0xFFFB8C00)),
      ],
      products: [
        const MockProduct(
            id: 'p1',
            name: 'Agua Fría',
            category: 'Bebidas',
            price: 1.50,
            stock: 50),
        const MockProduct(
            id: 'p2',
            name: 'Café',
            category: 'Bebidas',
            price: 1.75,
            stock: 30),
        const MockProduct(
            id: 'p3',
            name: 'Sandwich',
            category: 'Snacks',
            price: 3.50,
            stock: 15),
        const MockProduct(
            id: 'p4',
            name: 'Chips',
            category: 'Snacks',
            price: 1.25,
            stock: 40),
        const MockProduct(
            id: 'p5',
            name: 'Aceite Motor',
            category: 'Auto',
            price: 8.99,
            stock: 20),
        const MockProduct(
            id: 'p6',
            name: 'Ambientador',
            category: 'Auto',
            price: 3.99,
            stock: 25),
      ],
    ),
    MockStation(
      id: 's2',
      name: 'GasStation Ponce',
      address: 'Calle Luna 456, Ponce, PR',
      isOpen: true,
      services: ['Tienda', 'Aire'],
      fuels: [
        const MockFuel(
            id: 'f4',
            type: 'Regular',
            pricePerLiter: 0.93,
            available: true,
            color: Color(0xFF43A047)),
        const MockFuel(
            id: 'f5',
            type: 'Super',
            pricePerLiter: 1.08,
            available: true,
            color: Color(0xFF1E88E5)),
      ],
      products: [
        const MockProduct(
            id: 'p7',
            name: 'Agua Fría',
            category: 'Bebidas',
            price: 1.50,
            stock: 45),
        const MockProduct(
            id: 'p8',
            name: 'Jugo',
            category: 'Bebidas',
            price: 2.25,
            stock: 20),
        const MockProduct(
            id: 'p9',
            name: 'Galletas',
            category: 'Snacks',
            price: 1.00,
            stock: 35),
      ],
    ),
    MockStation(
      id: 's3',
      name: 'GasStation San Juan',
      address: 'Ave. Fernández Juncos 789, San Juan, PR',
      isOpen: false,
      services: ['Car Wash', 'Tienda', 'ATM', 'Aire'],
      fuels: [
        const MockFuel(
            id: 'f6',
            type: 'Regular',
            pricePerLiter: 0.97,
            available: true,
            color: Color(0xFF43A047)),
        const MockFuel(
            id: 'f7',
            type: 'Super',
            pricePerLiter: 1.12,
            available: true,
            color: Color(0xFF1E88E5)),
        const MockFuel(
            id: 'f8',
            type: 'Diesel',
            pricePerLiter: 1.07,
            available: true,
            color: Color(0xFFFB8C00)),
      ],
      products: [],
    ),
  ];

  // Orders
  static List<MockOrder> orders = [
    MockOrder(
      id: 'ORD001',
      stationName: 'GasStation Mayagüez',
      type: 'fuel',
      status: 'completed',
      total: 25.00,
      date: DateTime.now().subtract(const Duration(days: 2)),
      pumpNumber: 3,
      fuelType: 'Regular',
      items: ['Regular - 26.3L'],
    ),
    MockOrder(
      id: 'ORD002',
      stationName: 'GasStation Ponce',
      type: 'products',
      status: 'completed',
      total: 6.75,
      date: DateTime.now().subtract(const Duration(days: 5)),
      pickupCode: 'ABC123',
      items: ['Agua Fría x2', 'Chips x1'],
    ),
    MockOrder(
      id: 'ORD003',
      stationName: 'GasStation Mayagüez',
      type: 'fuel',
      status: 'pending',
      total: 40.00,
      date: DateTime.now().subtract(const Duration(hours: 1)),
      pumpNumber: 5,
      fuelType: 'Super',
      items: ['Super - 36.4L'],
    ),
  ];

  // Notifications
  static List<MockNotification> notifications = [
    MockNotification(
      id: 'n1',
      title: 'Orden autorizada ✅',
      message: 'Tu orden en GasStation Mayagüez ha sido autorizada por \$40.00.',
      read: false,
      date: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
    MockNotification(
      id: 'n2',
      title: 'Orden completada 🎉',
      message: 'Tu orden de combustible en GasStation Ponce fue completada.',
      read: false,
      date: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    MockNotification(
      id: 'n3',
      title: 'Bienvenido a GasStation 👋',
      message: 'Gracias por registrarte. Disfruta de nuestros servicios.',
      read: true,
      date: DateTime.now().subtract(const Duration(days: 7)),
    ),
  ];
}
