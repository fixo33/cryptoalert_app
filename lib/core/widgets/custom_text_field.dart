import 'package:tradevigil/core/styles/styles.dart';
import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final String? Function(String?)? validator;

  const CustomTextField({
    required this.controller,
    this.hintText,
    this.validator,
    this.labelText,
    super.key,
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
      ),
    );
  }
}
