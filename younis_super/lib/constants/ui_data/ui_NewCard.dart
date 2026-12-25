// import 'dart:ui' as ui;
// import 'package:flutter/material.dart'; // Add this import

// // Define a theme-aware card color
// Color _cardColor(BuildContext context) {
//   return Theme.of(context).cardColor; // Get the card color from the theme
// }

// // Copy this CustomOutlineer code to the Bottom of the File
// class RPSCustomOutlineer extends CustomOutlineer {
//   final BuildContext _context;

//   RPSCustomOutlineer(this._context); // Pass the BuildContext to the painter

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