
enum DriverStatus {
  disponible,
  ocupado,
  desconectado
}

enum OrderStatus {
  readyForPickup,
  enCamino,
  delivered,
  cancelled
}

enum BatchStatus {
  pending,      // Creado, esperando asignación
  assigned,     // Asignado a conductor, aún no iniciado
  inRoute,     // Conductor en ruta entregando
  completed,    // Todas las entregas finalizadas
  cancelled
}

class User {
  String id;
  String name;
  String email;
  String role; // 'driver' | 'admin'

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });
}

class Driver {
  String id;
  String name;
  String email;
  String phone;
  String vehicleType; // 'moto', 'auto', 'bicicleta'
  String licensePlate;
  DriverStatus status;
  double lat;
  double lng;
  String? currentBatchId;

  Driver({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.vehicleType,
    required this.licensePlate,
    this.status = DriverStatus.disponible,
    this.lat = 0.0,
    this.lng = 0.0,
    this.currentBatchId,
  });
}

class OrderItem {
  String name;
  int quantity;
  double price;

  OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
  });
}

class Order {
  String id;
  String customerName;
  String address;
  double lat;
  double lng;
  List<OrderItem> items;
  double total;
  OrderStatus status;
  String? notes;

  Order({
    required this.id,
    required this.customerName,
    required this.address,
    required this.lat,
    required this.lng,
    required this.items,
    required this.total,
    this.status = OrderStatus.readyForPickup,
    this.notes,
  });
}

class DeliveryBatch {
  String id;
  String restaurantName;
  double restaurantLat;
  double restaurantLng;
  List<Order> orders;
  BatchStatus status;
  double estimatedDistance; // km
  int estimatedTime; // minutos
  double estimatedEarnings; // $
  String? driverId;
  DateTime createdAt;

  DeliveryBatch({
    required this.id,
    required this.restaurantName,
    required this.restaurantLat,
    required this.restaurantLng,
    required this.orders,
    this.status = BatchStatus.pending,
    required this.estimatedDistance,
    required this.estimatedTime,
    required this.estimatedEarnings,
    this.driverId,
    required this.createdAt,
  });
}
