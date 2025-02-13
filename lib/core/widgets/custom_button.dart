import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const CustomButton({required this.text, required this.onPressed, super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: AppStyles.primaryButtonStyle,
      onPressed: onPressed,
      child: Text(text),
    );
  }
}
