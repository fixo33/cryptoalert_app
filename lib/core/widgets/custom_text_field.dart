import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final String? labelText;

  const CustomTextField({
    required this.controller,
    required this.hintText,
    this.labelText,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: AppStyles.textFieldDecoration.copyWith(
        hintText: hintText,
        labelText: labelText,
      ),
    );
  }
}
