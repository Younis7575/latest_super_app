import 'package:flutter/material.dart';
import 'package:fuodz/utils/utils.dart';

class ArrowIndicator extends StatelessWidget {
  const ArrowIndicator(this.size, {Key? key}) : super(key: key);

  final double? size;
  @override
  Widget build(BuildContext context) {
    return Icon(
      Utils.isArabic ? Icons.chevron_left : Icons.chevron_right,
      size: size ?? 32,
    );
  }
}
