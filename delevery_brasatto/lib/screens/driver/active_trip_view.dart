import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/batch_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/status_badge.dart';

class ActiveTripView extends StatefulWidget {
  const ActiveTripView({super.key});

  @override
  State<ActiveTripView> createState() => _ActiveTripViewState();
}

class _ActiveTripViewState extends State<ActiveTripView> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  Order? _selectedOrder;

  @override
  void initState() {
    super.initState();
    _updateMarkers();
  }

  void _updateMarkers() {
    final batch = context.read<BatchService>().currentBatch;
    if (batch == null) return;

    setState(() {
      _markers.clear();
      
      // Restaurant Marker (only if not picked up)
      if (batch.status == BatchStatus.assigned) {
        _markers.add(
          Marker(
            markerId: const MarkerId('restaurant'),
            position: LatLng(batch.restaurantLat, batch.restaurantLng),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
            infoWindow: InfoWindow(title: batch.restaurantName),
          ),
        );
      }

      // Order Markers
      for (var i = 0; i < batch.orders.length; i++) {
        final order = batch.orders[i];
        if (order.status != OrderStatus.delivered && order.status != OrderStatus.cancelled) {
          _markers.add(
            Marker(
              markerId: MarkerId(order.id),
              position: LatLng(order.lat, order.lng),
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
              infoWindow: InfoWindow(title: 'Entrega ${i + 1}: ${order.customerName}'),
              onTap: () {
                setState(() => _selectedOrder = order);
              },
            ),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final batchService = context.watch<BatchService>();
    final batch = batchService.currentBatch;

    if (batch == null) return const SizedBox();

    return Scaffold(
      body: Stack(
        children: [
          // Map
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: LatLng(batch.restaurantLat, batch.restaurantLng),
              zoom: 14,
            ),
            onMapCreated: (controller) => _mapController = controller,
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          ),

          // Bottom Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.4,
            minChildSize: 0.2,
            maxChildSize: 0.8,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)],
                ),
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Viaje Activo',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${batch.orders.where((o) => o.status == OrderStatus.delivered).length} de ${batch.orders.length} completados',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                        StatusBadge(
                          text: batch.status.toString().split('.').last,
                          color: Colors.blue,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Main Action Button
                    if (batch.status == BatchStatus.assigned)
                      CustomButton(
                        text: 'Iniciar Viaje',
                        onPressed: () {
                          batchService.startTrip();
                          _updateMarkers();
                        },
                        color: Colors.orange,
                      ),

                    const SizedBox(height: 20),
                    const Text(
                      'Pedidos',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Orders List
                    ...batch.orders.map((order) => _buildOrderCard(order, batchService)),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Order order, BatchService batchService) {
    final isSelected = _selectedOrder?.id == order.id;
    final isDelivered = order.status == OrderStatus.delivered;

    return Card(
      elevation: isSelected ? 4 : 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected ? const BorderSide(color: Colors.orange, width: 2) : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: isDelivered ? Colors.green : Colors.orange,
                  child: Icon(
                    isDelivered ? Icons.check : Icons.person,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.customerName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(order.address),
                    ],
                  ),
                ),
                if (!isDelivered)
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () {
                      setState(() => _selectedOrder = order);
                      _mapController?.animateCamera(
                        CameraUpdate.newLatLng(LatLng(order.lat, order.lng)),
                      );
                    },
                  ),
              ],
            ),
            if (isSelected && !isDelivered && batchService.currentBatch?.status == BatchStatus.inRoute) ...[
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // Show details modal
                        _showOrderDetails(order);
                      },
                      child: const Text('Ver Detalle'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        batchService.deliverOrder(order.id);
                        setState(() => _selectedOrder = null);
                        _updateMarkers();
                      },
                      child: const Text('Entregar'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showOrderDetails(Order order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Detalle del Pedido',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            Text('Cliente: ${order.customerName}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Dirección: ${order.address}', style: const TextStyle(fontSize: 16)),
            if (order.notes != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.yellow[100],
                child: Text('Nota: ${order.notes}'),
              ),
            ],
            const SizedBox(height: 16),
            const Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: order.items.length,
                itemBuilder: (context, index) {
                  final item = order.items[index];
                  return ListTile(
                    title: Text(item.name),
                    leading: Text('${item.quantity}x'),
                    trailing: Text('\$${item.price}'),
                  );
                },
              ),
            ),
            const Divider(),
            Text(
              'Total: \$${order.total}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
            ),
          ],
        ),
      ),
    );
  }
}
