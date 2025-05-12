import 'dart:ui';
import 'package:flutter/material.dart';
import '../../domain/models/alert_details.dart';
import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';
import 'package:tradevigil/shared/presentation/widgets/general_widgets.dart';
import 'package:tradevigil/core/styles/styles.dart';

class AlertListItem extends StatelessWidget {
  final AlertDetails alertDetails;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate; // Nuevo callback

  const AlertListItem({
    required this.alertDetails,
    required this.onTap,
    required this.onEdit,
    required this.onToggleActive,
    required this.onDelete,
    required this.onDuplicate, // Agregar el nuevo callback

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

    final isActive = alertDetails.status == 'Active';

    Future<void> _showDeleteConfirmationDialog() async {
      return showDialog(
        context: context,
        builder: (BuildContext context) {
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: AlertDialog(
              backgroundColor: Colors.black87,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Colors.red.shade900,
                  width: 1,
                ),
              ),
              title: const Text(
                '¿Eliminar alerta?',
                style: TextStyle(color: Colors.white),
              ),
              content: const Text(
                '¿Estás seguro de que deseas eliminar esta alerta? Esta acción no se puede deshacer.',
                style: TextStyle(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onDelete();
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.red.shade900.withOpacity(0.3),
                  ),
                  child: const Text(
                    'Eliminar',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    Future<void> _showToggleActiveConfirmationDialog() async {
      return showDialog(
        context: context,
        builder: (BuildContext context) {
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: AlertDialog(
              backgroundColor: Colors.black87,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color:
                      isActive ? Colors.orange.shade900 : Colors.green.shade900,
                  width: 1,
                ),
              ),
              title: Text(
                isActive ? '¿Desactivar alerta?' : '¿Activar alerta?',
                style: const TextStyle(color: Colors.white),
              ),
              content: Text(
                isActive
                    ? '¿Estás seguro de que deseas desactivar esta alerta? No recibirás más notificaciones hasta que la vuelvas a activar.'
                    : '¿Estás seguro de que deseas activar esta alerta? Comenzarás a recibir notificaciones cuando se cumplan las condiciones.',
                style: const TextStyle(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onToggleActive();
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: (isActive
                            ? Colors.orange.shade900
                            : Colors.green.shade900)
                        .withOpacity(0.3),
                  ),
                  child: Text(
                    isActive ? 'Desactivar' : 'Activar',
                    style: TextStyle(
                        color: isActive ? Colors.orange : Colors.green),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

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
              //   color: const Color(0xFF18FFFF).withOpacity(0.4),
              //   width: 1,
              // ),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              onTap: onTap,
              title: Text(
                alertDetails.condition,
                style: titleStyle,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Símbolo
                      Image.network(
                        alertDetails.image,
                        width: 22,
                        height: 22,
                        errorBuilder: (_, __, ___) => Container(
                            width: 22, height: 22, color: Colors.grey),
                      ),
                      const SizedBox(width: 8),
                      Text(alertDetails.symbol.replaceAll('-', ''),
                          style: subtitleStyle),
                      buildDot(),
                      if (typesShowInterval.contains(alertDetails.type) &&
                          alertDetails.interval.isNotEmpty) ...[
                        Text(
                          alertDetails.interval,
                          style: subtitleStyle.copyWith(color: Colors.white30),
                        ),
                        buildDot(),
                      ],
                      Text(
                        alertDetails.status,
                        style: TextStyle(
                          color: isActive
                              ? Colors.greenAccent
                              : Colors.orangeAccent,
                          fontWeight: FontWeight.w600,
                          fontSize: subtitleStyle.fontSize,
                        ),
                      ),
                      buildDot(),
                      IconTheme(
                        data: const IconThemeData(size: 18),
                        child: alertDetails.type.iconWithColor(
                          Colors.white70,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: PopupMenuButton<_Action>(
                icon: const Icon(Icons.more_vert, color: Colors.white70),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                constraints: const BoxConstraints(
                  minWidth: 180,
                  maxWidth: 180,
                ),
                position: PopupMenuPosition.under,
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _Action.edit,
                    child: _buildMenuItem(Icons.edit, 'Editar'),
                  ),
                  PopupMenuItem(
                    value: isActive ? _Action.deactivate : _Action.activate,
                    child: Container(
                      width: double.infinity,
                      child: _buildMenuItem(
                        isActive ? Icons.pause_circle : Icons.play_circle_fill,
                        isActive ? 'Desactivar' : 'Activar',
                      ),
                    ),
                  ),
                  PopupMenuItem(
                    value: _Action.duplicate,
                    child: _buildMenuItem(Icons.content_copy, 'Duplicar'),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: _Action.delete,
                    child: _buildMenuItem(Icons.delete, 'Eliminar',
                        color: Colors.redAccent),
                  ),
                ],
                onSelected: (action) {
                  switch (action) {
                    case _Action.edit:
                      onEdit();
                      break;
                    case _Action.activate:
                    case _Action.deactivate:
                      _showToggleActiveConfirmationDialog();
                      break;
                    case _Action.delete:
                      _showDeleteConfirmationDialog();
                      break;
                    case _Action.duplicate:
                      onDuplicate();
                      break;
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String text, {Color? color}) {
    final textColor = color ?? Colors.white;
    return Container(
      width: double.infinity,
      child: Row(
        children: [
          Icon(icon, size: 20, color: textColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

enum _Action { edit, activate, deactivate, delete, duplicate }
