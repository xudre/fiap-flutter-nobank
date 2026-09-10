import 'package:flutter/material.dart';

class NoBankPageFrame extends StatelessWidget {
  const NoBankPageFrame({
    super.key,
    required this.child,
    this.maxWidth = 390,
    this.background,
  });

  final Widget child;
  final double maxWidth;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: background ?? Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}
