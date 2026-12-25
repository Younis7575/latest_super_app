import 'dart:math';
import 'package:flutter/material.dart';

class GlowingGalaxyButton extends StatefulWidget {
  final double width;
  final double height;
  final List<Color> colors;
  final VoidCallback onTap;
  final String buttonName;

  GlowingGalaxyButton({
    required this.width,
    required this.height,
    required this.colors,
    required this.onTap,
    required this.buttonName,
  });

  @override
  _GlowingGalaxyButtonState createState() => _GlowingGalaxyButtonState();
}

class _GlowingGalaxyButtonState extends State<GlowingGalaxyButton> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 2 * pi).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: widget.colors,
                stops: [0.3, 0.5, 0.7, 0.9],
                center: Alignment(cos(_animation.value), sin(_animation.value)),
                radius: 1.5,
              ),
              // borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: widget.colors.last.withOpacity(0.3),
                  blurRadius: 15,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Center(
              child: Text(
                widget.buttonName,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}