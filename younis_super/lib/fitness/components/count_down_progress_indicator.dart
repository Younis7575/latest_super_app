import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:fuodz/fitness/fitness_controller/CountDownController.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:get/get.dart';

class CountDownProgressIndicator extends StatefulWidget {
  final int duration;
  final Color backgroundColor;
  final Color valueColor;
  final double strokeWidth;
  final int initialPosition;
  final TextStyle? timeTextStyle;
  final String Function(int seconds)? timeFormatter;
  final TextStyle? labelTextStyle;
  final String? text;
  final bool autostart;

  const CountDownProgressIndicator({
    Key? key,
    required this.duration,
    this.initialPosition = 0,
    required this.backgroundColor,
    required this.valueColor,
    this.timeTextStyle,
    this.timeFormatter,
    this.labelTextStyle,
    this.strokeWidth = 10,
    this.text,
    this.autostart = true,
  })  : assert(duration > 0),
        assert(initialPosition < duration),
        super(key: key);

  @override
  _CountDownProgressIndicatorState createState() => _CountDownProgressIndicatorState();
}

class _CountDownProgressIndicatorState extends State<CountDownProgressIndicator> with SingleTickerProviderStateMixin {
  late Animation<double> _animation;
  late AnimationController _animationController;
  late CountDownController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(CountDownController());
    controller.init(widget.duration, onComplete: () {
      // handle completion logic here if needed
    });

    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.duration),
    );

    _animation = Tween<double>(
      begin: widget.initialPosition.toDouble(),
      end: widget.duration.toDouble(),
    ).animate(_animationController);

    _animationController.addListener(() {
      int j = (widget.duration - _animation.value).round();
      controller.countdown(j);
      controller.remainingSeconds.value = j;
    });

    if (widget.autostart) {
      controller.start(_animationController);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() {
                return Text(
                  widget.timeFormatter?.call(controller.remainingSeconds.value) ??
                      controller.remainingSeconds.value.toString(),
                  style: widget.timeTextStyle ?? boldTextStyle(size: 75),
                ).paddingSymmetric(horizontal: 16);
              }),
            ],
          ),
        ),
      ],
    );
  }
}
