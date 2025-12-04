import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

class BatchService with ChangeNotifier {
  DeliveryBatch? _currentBatch;
  DeliveryBatch? _incomingBatch;

  DeliveryBatch? get currentBatch => _currentBatch;
  DeliveryBatch? get incomingBatch => _incomingBatch;

  // Mock data generation
  void checkForNewBatches() {
    // Simulate receiving a new batch offer
    _incomingBatch = DeliveryBatch(
      id: const Uuid().v4(),
      restaurantName: 'Brasatto',
      restaurantLat: 18.4861,
      restaurantLng: -69.9312,
      orders: [
        Order(
          id: 'ORD-001',
          customerName: 'María González',
          address: 'Av. Winston Churchill #45, Piantini',
          lat: 18.4801,
          lng: -69.9370,
          items: [
            OrderItem(name: 'Pizza Margherita', quantity: 1, price: 12.99),
            OrderItem(name: 'Coca Cola', quantity: 2, price: 2.50),
          ],
          total: 17.99,
          status: OrderStatus.readyForPickup,
          notes: 'Timbre azul, Apto 3B',
        ),
        Order(
          id: 'ORD-002',
          customerName: 'Carlos Rodríguez',
          address: 'Calle José Amado Soler #12, Naco',
          lat: 18.4785,
          lng: -69.9345,
          items: [
            OrderItem(name: 'Pasta Carbonara', quantity: 1, price: 14.99),
            OrderItem(name: 'Ensalada César', quantity: 1, price: 8.99),
          ],
          total: 23.98,
          status: OrderStatus.readyForPickup,
          notes: 'Casa color blanco',
        ),
        Order(
          id: 'ORD-003',
          customerName: 'Ana Martínez',
          address: 'Av. Tiradentes #78, Naco',
          lat: 18.4772,
          lng: -69.9358,
          items: [
            OrderItem(name: 'Lasagna Bolognesa', quantity: 2, price: 16.99),
            OrderItem(name: 'Agua Mineral', quantity: 3, price: 1.50),
          ],
          total: 38.48,
          status: OrderStatus.readyForPickup,
        ),
      ],
      estimatedDistance: 4.2,
      estimatedTime: 25,
      estimatedEarnings: 18.50,
      createdAt: DateTime.now(),
      status: BatchStatus.pending,
    );
    notifyListeners();
  }

  void acceptBatch() {
    if (_incomingBatch != null) {
      _currentBatch = _incomingBatch;
      _currentBatch!.status = BatchStatus.assigned;
      _incomingBatch = null;
      notifyListeners();
    }
  }

  void rejectBatch() {
    _incomingBatch = null;
    notifyListeners();
  }

  void startTrip() {
    if (_currentBatch != null) {
      _currentBatch!.status = BatchStatus.inRoute;
      for (var order in _currentBatch!.orders) {
        order.status = OrderStatus.enCamino;
      }
      notifyListeners();
    }
  }

  void deliverOrder(String orderId) {
    if (_currentBatch != null) {
      final order = _currentBatch!.orders.firstWhere((o) => o.id == orderId);
      order.status = OrderStatus.delivered;
      
      // Check if all orders are delivered
      if (_currentBatch!.orders.every((o) => o.status == OrderStatus.delivered || o.status == OrderStatus.cancelled)) {
        completeTrip();
      } else {
        notifyListeners();
      }
    }
  }

  void completeTrip() {
    if (_currentBatch != null) {
      _currentBatch!.status = BatchStatus.completed;
      // In a real app, we would archive this batch and clear current
      // For now, we'll keep it as completed for a moment or clear it
      Future.delayed(const Duration(seconds: 2), () {
        _currentBatch = null;
        notifyListeners();
      });
      notifyListeners();
    }
  }
}
