import 'package:tradevigil/core/styles/styles.dart';
import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;

  const CustomTextField({
    required this.controller,
    this.hintText,
    this.validator,
    this.labelText,
    super.key,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.0,
      child: TextFormField(
        cursorColor: Colors.cyanAccent,
        controller: controller,
        decoration: textFieldDecoration.copyWith(
          hintText: hintText,
          labelText: labelText,
        ),
        validator: validator,
        style: dropdownTextStyle,
        onChanged: onChanged,
      ),
    );
  }
}
