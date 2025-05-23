import 'package:flutter/material.dart';

class SectionTitle extends StatelessWidget {
  final String text;
  final Color color;
  final List<Shadow>? shadows;

  const SectionTitle({
    super.key,
    required this.text,
    this.color = Colors.white,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
            // shadows: shadows ??
            //     const [
            //       Shadow(
            //         blurRadius: 4.0,
            //         color: Colors.blueAccent,
            //         offset: Offset(1.0, 1.0),
            //       ),
            //     ],
          ),
    );
  }
}
