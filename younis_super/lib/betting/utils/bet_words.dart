import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Time left until a match starts (upcoming) or ends (live), as "2d 3h", "3h 5m" or "5m".
String timeLeft(String? start, String? end) {
  final now = DateTime.now();
  var to = DateTime.tryParse(start ?? '');
  if (to == null || !to.isAfter(now)) to = DateTime.tryParse(end ?? '');
  if (to == null) return '';
  final left = to.difference(now);
  if (left.isNegative) return '0m';
  if (left.inDays > 0) return '${left.inDays}d ${left.inHours % 24}h';
  if (left.inHours > 0) return '${left.inHours}h ${left.inMinutes % 60}m';
  return '${left.inMinutes}m';
}

String maxStakeText(String limit) =>
    limit.isEmpty ? 'Choose an option above' : 'Maximum $limit USD Predict in this option';

/// "If you win, you get back 5.40 USD", for the amount that is typed in right now.
class WinText extends StatelessWidget {
  const WinText({super.key, required this.amount, required this.ratio});

  final TextEditingController amount;
  final RxDouble ratio;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: amount,
      builder: (context, value, _) => Obx(() {
        final win = (double.tryParse(value.text.trim()) ?? 0) * ratio.value;
        return Text(
          'If you win, you get back ${win.toStringAsFixed(2)} USD',
          style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
        );
      }),
    );
  }
}
