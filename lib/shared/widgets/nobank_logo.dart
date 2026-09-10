import 'package:flutter/material.dart';

class NoBankLogo extends StatelessWidget {
  const NoBankLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'NoBank',
      image: true,
      child: Image.asset(
        'assets/images/nobank_logo.png',
        width: 96,
        height: 26,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    );
  }
}
