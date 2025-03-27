import 'package:flutter/material.dart';
import '../../domain/models/alert_details.dart'; // Import the new AlertDetails class

class AlertListItem extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onTap;
  final AlertDetails alertDetails; // Use the new AlertDetails class

  const AlertListItem({
    required this.title,
    required this.description,
    required this.onTap,
    required this.alertDetails, // Use the new AlertDetails class
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: Text('${alertDetails.symbol} ${alertDetails.condition}',
            style: const TextStyle(fontWeight: FontWeight.w400)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8), // Espacio entre el título y el subtítulo
            Row(
              children: [
                Image.network(
                  alertDetails.image, // Use the image from AlertDetails
                  width: 22,
                  height: 22,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 22,
                      width: 22,
                      color: Colors.grey, // o una imagen por defecto
                    );
                  },
                ),
                _buildDot(),
                Text(alertDetails.symbol),
                _buildDot(),
                if (alertDetails.interval.isNotEmpty) ...[
                  Text(alertDetails.interval),
                  _buildDot(),
                ],
                Text(
                  alertDetails.status,
                  style: TextStyle(
                    color: alertDetails.status == 'Active'
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
                _buildDot(),
                Text(alertDetails.type),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }

  // Función auxiliar para crear el punto
  Widget _buildDot() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Container(
        width: 4,
        height: 4,
        decoration: const BoxDecoration(
          color: Colors.grey, // Color del punto
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
