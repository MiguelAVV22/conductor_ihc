import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/batch_service.dart';
import 'trip_request_modal.dart';
import 'active_trip_view.dart';

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  GoogleMapController? _mapController;
  
  // Default location (Santo Domingo)
  static const LatLng _defaultLocation = LatLng(18.4861, -69.9312);

  @override
  void initState() {
    super.initState();
    // Simulate receiving a batch offer after a few seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        context.read<BatchService>().checkForNewBatches();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final batchService = context.watch<BatchService>();
    final driver = authService.currentDriver;
    final currentBatch = batchService.currentBatch;

    // Listen for incoming batches
    if (batchService.incomingBatch != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => TripRequestModal(batch: batchService.incomingBatch!),
        );
      });
    }

    if (currentBatch != null) {
      return const ActiveTripView();
    }

    return Scaffold(
      body: Stack(
        children: [
          // Background Map
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: _defaultLocation,
              zoom: 14,
            ),
            onMapCreated: (controller) => _mapController = controller,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
          ),

          // Header
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Colors.orange,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              driver?.name ?? 'Conductor',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              driver?.vehicleType ?? '',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildStatusIndicator(driver?.status ?? DriverStatus.desconectado),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.logout),
                        onPressed: () => authService.logout(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom Status Panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (driver?.status == DriverStatus.disponible) ...[
                    const Text(
                      'Esperando Viajes',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Estás disponible para recibir asignaciones',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 24),
                    const LinearProgressIndicator(
                      backgroundColor: Colors.orangeAccent,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                    ),
                  ] else ...[
                    const Text(
                      'Estás Desconectado',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          authService.updateDriverStatus(DriverStatus.disponible);
                        },
                        child: const Text('Conectar'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(DriverStatus status) {
    Color color;
    String text;

    switch (status) {
      case DriverStatus.disponible:
        color = Colors.green;
        text = 'DISPONIBLE';
        break;
      case DriverStatus.ocupado:
        color = Colors.orange;
        text = 'OCUPADO';
        break;
      case DriverStatus.desconectado:
        color = Colors.grey;
        text = 'OFFLINE';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
