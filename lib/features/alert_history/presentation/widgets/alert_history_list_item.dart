import 'dart:ui'; // Para BackdropFilter
import 'package:tradevigil/features/alert_history/domain/models/alert_history_with_images_dto.dart';
import 'package:tradevigil/features/alerts/domain/constants/notification_templates.dart';
import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';
import 'package:tradevigil/shared/presentation/widgets/general_widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AlertHistoryListItem extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final AlertHistoryWithImagesDto alertHistory;

  const AlertHistoryListItem({
    required this.title,
    required this.onTap,
    required this.alertHistory,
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

    final alertWithImagesDto = alertHistory.alert;

    final formattedTitle = formatNotification(
      alertType: alertWithImagesDto.alertType.key,
      condition: alertWithImagesDto.alertCondition?.key ?? 'default',
      params: {
        'symbol': alertWithImagesDto.symbol,
        'conditionValue': alertWithImagesDto.conditionValue.toString(),
        'changePercent': alertWithImagesDto.conditionValue.toString(),
        'period': alertWithImagesDto.indicatorValue.toString(),
        'volumeMultiplier': alertWithImagesDto.volumeMultiplier.toString(),
        'bars': alertWithImagesDto.conditionValue2.toString(),
      },
    );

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
                formattedTitle,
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
                        alertWithImagesDto.baseImageUrl,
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
                      Text(alertWithImagesDto.symbol,
                          style: const TextStyle(color: Colors.white70)),
                      buildDot(),
                      if (alertWithImagesDto.interval != null &&
                          typesShowInterval
                              .contains(alertWithImagesDto.alertType)) ...[
                        Text(alertWithImagesDto.interval!,
                            style: const TextStyle(color: Colors.white70)),
                        buildDot(),
                      ],
                      Text(
                        alertHistory.executedAt != null
                            ? 'Executed'
                            : 'Pending',
                        style: TextStyle(
                          color: alertHistory.executedAt != null
                              ? Colors.orangeAccent
                              : Colors.greenAccent,
                        ),
                      ),
                      buildDot(),
                      IconTheme(
                        data: const IconThemeData(
                            size: 20, color: Colors.white70),
                        child: alertWithImagesDto.alertType
                            .iconWithColor(Colors.white70),
                      ),
                      buildDot(),
                      Row(
                        children: [
                          const Icon(Icons.access_time,
                              size: 20, color: Colors.white70),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat("d MMM, HH:mm")
                                .format(alertHistory.executedAt),
                            style: const TextStyle(
                                fontSize: 14, color: Colors.white70),
                          ),
                        ],
                      )
                    ],
                  ),
                ],
              ),
              // trailing:
              // const Icon(Icons.arrow_forward_ios, color: Colors.white70),
              onTap: onTap,
            ),
          ),
        ),
      ),
    );
  }
}
