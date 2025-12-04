import 'package:flutter/material.dart';
import '../models/models.dart';

class AuthService with ChangeNotifier {
  User? _currentUser;
  Driver? _currentDriver;

  User? get currentUser => _currentUser;
  Driver? get currentDriver => _currentDriver;

  bool get isAuthenticated => _currentUser != null;

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay

    // Mock login logic
    if (email.isNotEmpty && password.length >= 6) {
      _currentUser = User(
        id: 'user-123',
        name: 'Juan Pérez',
        email: email,
        role: 'driver',
      );
      
      _currentDriver = Driver(
        id: 'driver-123',
        name: 'Juan Pérez',
        email: email,
        phone: '809-555-1234',
        vehicleType: 'moto',
        licensePlate: 'A-123456',
        status: DriverStatus.disponible,
      );

      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String vehicleType,
    required String licensePlate,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    _currentUser = User(
      id: 'user-123',
      name: name,
      email: email,
      role: 'driver',
    );

    _currentDriver = Driver(
      id: 'driver-123',
      name: name,
      email: email,
      phone: phone,
      vehicleType: vehicleType,
      licensePlate: licensePlate,
      status: DriverStatus.disponible,
    );

    notifyListeners();
    return true;
  }

  void logout() {
    _currentUser = null;
    _currentDriver = null;
    notifyListeners();
  }

  void updateDriverStatus(DriverStatus status) {
    if (_currentDriver != null) {
      _currentDriver!.status = status;
      notifyListeners();
    }
  }
}
