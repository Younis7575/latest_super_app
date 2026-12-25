import 'package:flutter/material.dart';

class AnimatedOpacityWidget extends StatelessWidget {
  final Widget child;
  final bool isOpacity;
  final bool isPlayPause;
  final VoidCallback onTap;

  const AnimatedOpacityWidget(
      {super.key,
      required this.child,
      required this.isOpacity,
      this.isPlayPause = false,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isOpacity ? 1 : 0,
      duration: const Duration(milliseconds: 300),
      child: InkWell(
          onTap: isPlayPause
              ? onTap
              : isOpacity
                  ? onTap
                  : null,
          child: child),
    );
  }
}
