import 'package:tradevigil/core/styles/styles.dart';
import 'package:flutter/material.dart';

class CustomDropdownButtonFormField<T> extends StatelessWidget {
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final InputDecoration decoration;
  final Color dropdownColor;

  const CustomDropdownButtonFormField({
    required this.items,
    required this.value,
    required this.onChanged,
    required this.decoration,
    required this.dropdownColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.0,
      child: DropdownButtonFormField<T>(
        isExpanded: true,
        decoration: decoration,
        style: dropdownTextStyle,
        dropdownColor: dropdownColor,
        value: value,
        items: items,
        onChanged: onChanged,
        icon: Center(
          child: Icon(Icons.arrow_drop_down, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
