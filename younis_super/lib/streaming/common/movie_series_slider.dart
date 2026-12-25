import 'package:flutter/material.dart';
import 'package:fuodz/streaming/utils/color_res.dart';

class MovieSeriesSlider extends StatelessWidget {
  final double value;
  final double maxValue;
  final Function(double) onTrekPadChange;
  final Function(double) onChangeStart;
  final Function(double) onChangeEnd;
  const MovieSeriesSlider({
    super.key,
    required this.value,
    required this.onTrekPadChange,
    required this.maxValue,
    required this.onChangeStart,
    required this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbColor: Colors.transparent,
              valueIndicatorShape: const DropSliderValueIndicatorShape(),
              trackShape: const RectangularSliderTrackShape(),
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 9.0,
                disabledThumbRadius: 15,
                elevation: 0,
                pressedElevation: 0,
              ),
              disabledThumbColor: Colors.red,
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 0)),
          child: Slider(
            value: value,
            max: maxValue,
            min: 0,
            activeColor: ColorRes.bamboo,
            onChanged: onTrekPadChange,
            inactiveColor: ColorRes.darkGrey,
            label: value.toString(),
            onChangeStart: onChangeStart,
            onChangeEnd: onChangeEnd,
          ),
        ),
      ],
    );
  }
}
