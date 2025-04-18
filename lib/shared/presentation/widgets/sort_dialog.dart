import 'package:flutter/material.dart';

enum SortDirection { asc, desc }

class SortDialog extends StatefulWidget {
  final String initialField;
  final SortDirection initialDirection;
  final void Function(String, SortDirection) onApply;
  final Map<String, String> fields; // key: campo, value: label

  const SortDialog({
    required this.initialField,
    required this.initialDirection,
    required this.onApply,
    required this.fields,
    super.key,
  });

  @override
  State<SortDialog> createState() => _SortDialogState();
}

class _SortDialogState extends State<SortDialog> {
  late String _field;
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
              ...widget.fields.entries.map((entry) => _buildRadio<String>(
                    title: entry.value,
                    groupValue: _field,
                    value: entry.key,
                    onChanged: (v) => setState(() => _field = v!),
                  )),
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
