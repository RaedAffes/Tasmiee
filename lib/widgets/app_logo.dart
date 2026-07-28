import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/tasmiee.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
