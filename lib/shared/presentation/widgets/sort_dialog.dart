import 'package:flutter/material.dart';

enum SortField { creationDate, activationTime, message, name, symbol }

enum SortDirection { asc, desc }

class SortDialog extends StatefulWidget {
  final SortField initialField;
  final SortDirection initialDirection;
  final void Function(SortField, SortDirection) onApply;

  const SortDialog({
    required this.initialField,
    required this.initialDirection,
    required this.onApply,
    super.key,
  });

  @override
  State<SortDialog> createState() => _SortDialogState();
}

class _SortDialogState extends State<SortDialog> {
  late SortField _field;
  late SortDirection _dir;

  @override
  void initState() {
    super.initState();
    _field = widget.initialField;
    _dir = widget.initialDirection;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        color: Colors.white.withOpacity(0.05),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Ordenar por',
                  style: TextStyle(color: Colors.white, fontSize: 18)),
              const Divider(color: Colors.white24),
              _buildRadio<SortDirection>(
                title: 'Descendente',
                groupValue: _dir,
                value: SortDirection.desc,
                onChanged: (v) => setState(() => _dir = v!),
              ),
              _buildRadio<SortDirection>(
                title: 'Ascendente',
                groupValue: _dir,
                value: SortDirection.asc,
                onChanged: (v) => setState(() => _dir = v!),
              ),
              const Divider(color: Colors.white24),
              _buildRadio<SortField>(
                title: 'Fecha de creación',
                groupValue: _field,
                value: SortField.creationDate,
                onChanged: (v) => setState(() => _field = v!),
              ),
              _buildRadio<SortField>(
                title: 'Tiempo de activación',
                groupValue: _field,
                value: SortField.activationTime,
                onChanged: (v) => setState(() => _field = v!),
              ),
              _buildRadio<SortField>(
                title: 'Mensaje',
                groupValue: _field,
                value: SortField.message,
                onChanged: (v) => setState(() => _field = v!),
              ),
              _buildRadio<SortField>(
                title: 'Nombre',
                groupValue: _field,
                value: SortField.name,
                onChanged: (v) => setState(() => _field = v!),
              ),
              _buildRadio<SortField>(
                title: 'Nombre del símbolo',
                groupValue: _field,
                value: SortField.symbol,
                onChanged: (v) => setState(() => _field = v!),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  widget.onApply(_field, _dir);
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF18FFFF),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Aplicar',
                    style: TextStyle(color: Colors.black)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadio<T>({
    required String title,
    required T value,
    required T groupValue,
    required ValueChanged<T?> onChanged,
  }) {
    return RadioListTile<T>(
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      activeColor: const Color(0xFF18FFFF),
      title: Text(title, style: const TextStyle(color: Colors.white70)),
    );
  }
}
