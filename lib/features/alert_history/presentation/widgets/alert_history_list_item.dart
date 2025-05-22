import 'dart:ui'; // Para BackdropFilter
import 'package:tradevigil/features/alert_history/domain/models/alert_history_with_images_dto.dart';
import 'package:tradevigil/features/alerts/domain/constants/notification_templates.dart';
import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';
import 'package:tradevigil/shared/presentation/widgets/general_widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tradevigil/core/styles/styles.dart';
import 'package:tradevigil/features/alert_history/domain/extensions/alert_history_data_extension.dart';
import 'package:tradevigil/core/utils/number_format_utils.dart';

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

    final combinedData = alertHistory.combinedAlertData;

    final formattedTitle = formatNotification(
      alertType: (combinedData['alertType'] as AlertType).key,
      condition: (combinedData['alertCondition'] as AlertConditionType?)?.key ??
          'default',
      params: {
        'symbol': (combinedData['symbol'] as String).replaceAll('-', ''),
        'conditionValue':
            formatNumberHuman(combinedData['conditionValue'] as double),
        'changePercent':
            formatNumberHuman(combinedData['conditionValue'] as double),
        'period':
            formatNumberHuman((combinedData['indicatorValue'] as double?) ?? 0),
        'volumeMultiplier': (combinedData['volumeMultiplier'] as String?) ?? '',
        'bars': formatNumberHuman(
            (combinedData['conditionValue2'] as double?) ?? 0),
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
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              // border: Border.all(
              //   color: Colors.white.withOpacity(0.2),
              // ),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              title: Text(
                formattedTitle,
                style: titleStyle,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Image.network(
                        combinedData['baseImageUrl'] as String,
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
                      Text(
                          (combinedData['symbol'] as String)
                              .replaceAll('-', ''),
                          style: subtitleStyle),
                      buildDot(),
                      if (combinedData['interval'] != null &&
                          typesShowInterval
                              .contains(combinedData['alertType'])) ...[
                        Text(combinedData['interval'] as String,
                            style: const TextStyle(color: Colors.white30)),
                        buildDot(),
                      ],
                      // Text(
                      //   alertHistory.executedAt != null
                      //       ? 'Executed'
                      //       : 'Pending',
                      //   style: TextStyle(
                      //     color: alertHistory.executedAt != null
                      //         ? Colors.orangeAccent
                      //         : Colors.greenAccent,
                      //   ),
                      // ),
                      IconTheme(
                        data: const IconThemeData(),
                        child: (combinedData['alertType'] as AlertType)
                            .iconWithColor(Colors.white70, size: 18),
                      ),
                      buildDot(),
                      Row(
                        children: [
                          const Icon(Icons.access_time,
                              size: 16, color: Colors.white30),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat("d MMM, HH:mm")
                                .format(alertHistory.executedAt),
                            style: subtitleStyle.copyWith(
                              color: Colors.white30,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ],
              ),
              // trailing:
              // const Icon(Icons.arrow_forward_ios, color: Colors.white30),
              onTap: onTap,
            ),
          ),
        ),
      ),
    );
  }
}
