import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/batch_service.dart';
import '../../widgets/custom_button.dart';

class TripRequestModal extends StatelessWidget {
  final DeliveryBatch batch;

  const TripRequestModal({super.key, required this.batch});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Nueva Solicitud de Viaje',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Batching',
                  style: TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Restaurant Info
          Row(
            children: [
              const Icon(Icons.store, color: Colors.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  batch.restaurantName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${batch.orders.length} entregas',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Stats Cards
          Row(
            children: [
              _buildStatCard(
                Icons.timer,
                '${batch.estimatedTime} min',
                Colors.blue,
              ),
              const SizedBox(width: 8),
              _buildStatCard(
                Icons.directions,
                '${batch.estimatedDistance} km',
                Colors.blue,
              ),
              const SizedBox(width: 8),
              _buildStatCard(
                Icons.attach_money,
                '\$${batch.estimatedEarnings}',
                Colors.green,
                isHighlighted: true,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Orders List Preview
          const Text(
            'Ruta de Entregas:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...batch.orders.asMap().entries.map((entry) {
            final index = entry.key + 1;
            final order = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.orange,
                    child: Text(
                      '$index',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customerName,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          order.address,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 24),

          // Actions
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Rechazar',
                  onPressed: () {
                    context.read<BatchService>().rejectBatch();
                    Navigator.pop(context);
                  },
                  color: Colors.grey[300],
                  textColor: Colors.black,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomButton(
                  text: 'Aceptar Viaje',
                  onPressed: () {
                    context.read<BatchService>().acceptBatch();
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String text, Color color, {bool isHighlighted = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isHighlighted ? color.withOpacity(0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: isHighlighted ? Border.all(color: color) : null,
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isHighlighted ? color : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
