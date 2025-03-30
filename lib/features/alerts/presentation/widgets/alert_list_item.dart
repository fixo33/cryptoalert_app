import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:crypto_alert/shared/presentation/widgets/general_widgets.dart';
import 'package:flutter/material.dart';
import '../../domain/models/alert_details.dart';

class AlertListItem extends StatelessWidget {
  final String
      title; // Puedes eliminar este parámetro si se genera dinámicamente
  final String description; // Opcional, según convenga
  final VoidCallback onTap;
  final AlertDetails alertDetails;

  const AlertListItem({
    required this.title,
    required this.description,
    required this.onTap,
    required this.alertDetails,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    const typesShowInterval = [
      AlertType.PERCENTAGE,
      AlertType.RSI,
      AlertType.EMA,
      AlertType.VOLUME,
    ];

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: Text(
          alertDetails.condition,
          style: const TextStyle(fontWeight: FontWeight.w400),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Image.network(
                  alertDetails.image,
                  width: 22,
                  height: 22,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 22,
                      width: 22,
                      color: Colors.grey,
                    );
                  },
                ),
                SizedBox(width: 8),
                Text(alertDetails.symbol),
                // buildDot(),
                buildDot(),
                if (alertDetails.interval.isNotEmpty &&
                    typesShowInterval.contains(alertDetails.type)) ...[
                  Text(alertDetails.interval),
                  buildDot(),
                ],
                Text(
                  alertDetails.status,
                  style: TextStyle(
                    color: alertDetails.status == 'Active'
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
                buildDot(),
                IconTheme(
                  data: const IconThemeData(size: 20),
                  child: alertDetails.type.iconWithColor(Colors.grey),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}
