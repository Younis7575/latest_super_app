import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class AllAppLoader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(PaintColor.PaintBlue),
      ),
    );
  }
}
