import 'dart:ui'; // Para BackdropFilter
import 'package:flutter/material.dart';
import '../../domain/models/alert_details.dart';
import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';
import 'package:tradevigil/shared/presentation/widgets/general_widgets.dart'; // Asume que aquí se encuentra la función buildDot()

class AlertListItem extends StatelessWidget {
  final String title; // Opcional, se puede generar a partir de alertDetails
  final String description; // Texto descriptivo adicional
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
    // Tipos para los cuales se mostrará el intervalo
    const typesShowInterval = [
      AlertType.PERCENTAGE,
      AlertType.RSI,
      AlertType.EMA,
      AlertType.VOLUME,
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
              ),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              title: Text(
                alertDetails.condition,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                ),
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
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      Text(alertDetails.symbol,
                          style: const TextStyle(color: Colors.white70)),
                      buildDot(),
                      if (alertDetails.interval.isNotEmpty &&
                          typesShowInterval.contains(alertDetails.type)) ...[
                        Text(alertDetails.interval,
                            style: const TextStyle(color: Colors.white70)),
                        buildDot(),
                      ],
                      Text(
                        alertDetails.status,
                        style: TextStyle(
                          color: alertDetails.status == 'Active'
                              ? Colors.greenAccent
                              : Colors.orangeAccent,
                        ),
                      ),
                      buildDot(),
                      IconTheme(
                        data: const IconThemeData(
                            size: 20, color: Colors.white70),
                        child: alertDetails.type.iconWithColor(Colors.white70),
                      ),
                    ],
                  ),
                ],
              ),
              trailing:
                  const Icon(Icons.arrow_forward_ios, color: Colors.white70),
              onTap: onTap,
            ),
          ),
        ),
      ),
    );
  }
}
