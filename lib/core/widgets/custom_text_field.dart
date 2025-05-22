import 'package:tradevigil/core/styles/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final bool onlyDecimal;

  const CustomTextField({
    required this.controller,
    this.hintText,
    this.validator,
    this.labelText,
    super.key,
    this.onChanged,
    this.onlyDecimal = false,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) {
      // Al perder el foco, formatear el valor
      final raw = widget.controller.text.replaceAll(RegExp(r'[^0-9\.]'), '');
      if (raw.isEmpty) return;
      final num? value = num.tryParse(raw);
      if (value != null) {
        final formatted = _formatNumber(value);
        widget.controller.text = formatted;
      }
    } else {
      // Al ganar foco, mostrar el valor crudo (sin separadores)
      final raw = widget.controller.text.replaceAll(RegExp(r'[^0-9\.]'), '');
      widget.controller.text = raw;
    }
  }

  String _formatNumber(num value) {
    final formatter = NumberFormat('#,##0.########', 'en_US');
    return formatter.format(value);
  }

  String _getRawValue(String formatted) {
    return formatted.replaceAll(RegExp(r'[^0-9\.]'), '');
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.0,
      child: TextFormField(
        focusNode: _focusNode,
        cursorColor: Colors.cyanAccent,
        controller: widget.controller,
        keyboardType:
            TextInputType.numberWithOptions(decimal: true, signed: false),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^(\d+)?(\.\d{0,8})?')),
          // Solo números positivos y decimales
          _DecimalNumberFormatter(),
        ],
        decoration: textFieldDecoration.copyWith(
          hintText: widget.hintText,
          labelText: widget.labelText,
        ),
        validator: widget.validator,
        style: dropdownTextStyle,
        onChanged: (value) {
          // Solo notificar el valor crudo
          final raw = _getRawValue(value);
          widget.onChanged?.call(raw);
        },
      ),
    );
  }
}

class _DecimalNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    // Permitir solo un punto decimal y sin negativos
    if (text.isEmpty) return newValue;
    if (text.startsWith('-')) return oldValue;
    if (RegExp(r'^\d*\.?\d*').hasMatch(text)) {
      // Solo un punto decimal
      if ('.'.allMatches(text).length > 1) {
        return oldValue;
      }
      return newValue;
    }
    return oldValue;
  }
}
