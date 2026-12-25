

// import 'dart:ui' as ui;
// import 'package:flutter/material.dart';  

// Color _cardColor(BuildContext context) {
//   return Theme.of(context).cardColor;  
// }
 
// class PaintCard extends CustomOutlineer {
//   final BuildContext _context;

//   PaintCard(this._context); // Accept the BuildContext in the constructor

//   @override
//   void paint(Canvas canvas, Size size) {
//     Paint paint_0_fill = Paint()..style = PaintingStyle.fill;
//     paint_0_fill.color = _cardColor(_context).withOpacity(1.0); // Use the theme-aware card color
//     canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint_0_fill);
//   }

//   @override
//   bool shouldRepaint(covariant CustomOutlineer oldDelegate) {
//     return true;
//   }
// }