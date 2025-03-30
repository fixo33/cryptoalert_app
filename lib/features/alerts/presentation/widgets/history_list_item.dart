import 'package:crypto_alert/features/alerts/domain/constants/notification_templates.dart';
import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert_with_images_dto.dart';
import 'package:crypto_alert/shared/presentation/widgets/general_widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HistoryListItem extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final AlertWithImagesDto alertWithImagesDto;

  const HistoryListItem({
    required this.title,
    required this.onTap,
    required this.alertWithImagesDto,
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

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: Text(
          formattedTitle,
          style: const TextStyle(fontWeight: FontWeight.w400),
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
                      color: Colors.grey,
                    );
                  },
                ),
                SizedBox(width: 8),
                Text(alertWithImagesDto.symbol),
                // buildDot(),
                buildDot(),
                if (alertWithImagesDto.interval != null &&
                    typesShowInterval
                        .contains(alertWithImagesDto.alertType)) ...[
                  Text(alertWithImagesDto.interval!),
                  buildDot(),
                ],
                Text(
                  alertWithImagesDto.lastNotifiedAt != null
                      ? 'Executed'
                      : 'Pending',
                  style: TextStyle(
                    color: alertWithImagesDto.active
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
                buildDot(),
                IconTheme(
                  data: const IconThemeData(size: 20),
                  child:
                      alertWithImagesDto.alertType.iconWithColor(Colors.grey),
                ),
                buildDot(),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 20, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      alertWithImagesDto.lastNotifiedAt != null
                          ? DateFormat("d MMM, HH:mm")
                              .format(alertWithImagesDto.lastNotifiedAt!)
                          : 'No notifications',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                )
              ],
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
