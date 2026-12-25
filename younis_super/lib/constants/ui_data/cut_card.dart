import 'dart:math' as math;

import 'package:flutter/material.dart';

/// One outline for every card: the top right and bottom left corners are cut at 45 degrees, the other two are
/// softly rounded. The cut has the same size on each card, whatever the card's width or height.
Path cutCardPath(Size size, {double cut = 16, double radius = 6, double inset = 0}) {
  final l = inset, t = inset, r = size.width - inset, b = size.height - inset;
  final side = math.max(0.0, math.min(r - l, b - t));
  final c = math.min(cut, side * 0.28), k = math.min(radius, side * 0.2);
  final corner = Radius.circular(k), soft = Radius.circular(k * 1.6);
  final d = k * 0.45;
  return Path()
    ..moveTo(l + k, t)
    ..lineTo(r - c - d, t)
    ..arcToPoint(Offset(r - c + d, t + d), radius: soft)
    ..lineTo(r - d, t + c - d)
    ..arcToPoint(Offset(r, t + c + d), radius: soft)
    ..lineTo(r, b - k)
    ..arcToPoint(Offset(r - k, b), radius: corner)
    ..lineTo(l + c + d, b)
    ..arcToPoint(Offset(l + c - d, b - d), radius: soft)
    ..lineTo(l + d, b - c + d)
    ..arcToPoint(Offset(l, b - c - d), radius: soft)
    ..lineTo(l, t + k)
    ..arcToPoint(Offset(l + k, t), radius: corner)
    ..close();
}

/// Paints the card behind its content.
class CutCardPainter extends CustomPainter {
  const CutCardPainter({this.fill, this.stroke = const Color(0xff5B5C63), this.cut = 16, this.strokeWidth = 1.2});

  final Color? fill;
  final Color stroke;
  final double cut;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final path = cutCardPath(size, cut: cut, inset: strokeWidth / 2);
    if (fill != null) {
      canvas.drawPath(path, Paint()..color = fill!);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..color = stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CutCardPainter old) =>
      old.fill != fill || old.stroke != stroke || old.cut != cut || old.strokeWidth != strokeWidth;
}

/// A card: the painter draws it, and the content (pictures above all) is cut to the same outline.
class CutCard extends StatelessWidget {
  const CutCard({super.key, required this.painter, this.child, this.size = Size.zero});

  final CutCardPainter painter;
  final Widget? child;
  final Size size;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: size,
        painter: painter,
        foregroundPainter: CutCardPainter(stroke: painter.stroke, cut: painter.cut, strokeWidth: painter.strokeWidth),
        child: child == null ? null : ClipPath(clipper: CutCardClipper(cut: painter.cut), child: child),
      );
}

/// Cuts a picture to the same outline, so that it never covers the card's cut corners.
class CutCardClipper extends CustomClipper<Path> {
  const CutCardClipper({this.cut = 16});

  final double cut;

  @override
  Path getClip(Size size) => cutCardPath(size, cut: cut);

  @override
  bool shouldReclip(covariant CutCardClipper old) => old.cut != cut;
}
