import 'dart:async';

import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ExamTimerContainer extends StatefulWidget {
  final int examDurationInSeconds;
  final Function navigateToResultScreen;
  const ExamTimerContainer({
    Key? key,
    required this.examDurationInSeconds,
    required this.navigateToResultScreen,
  }) : super(key: key);

  @override
  ExamTimerContainerState createState() => ExamTimerContainerState();
}

class ExamTimerContainerState extends State<ExamTimerContainer> {
  late int minutesLeft = widget.examDurationInSeconds ~/ 60;
  late int secondsLeft = widget.examDurationInSeconds % 60;

  void startTimer() {
    examTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (minutesLeft == 0 && secondsLeft == 0) {
        timer.cancel();
        widget.navigateToResultScreen();
      } else {
        if (secondsLeft == 0) {
          secondsLeft = 59;
          minutesLeft--;
        } else {
          secondsLeft--;
        }
        setState(() {});
      }
    });
  }

  Timer? examTimer;


  void cancelTimer() {
    if (kDebugMode) {
      print("Cancel timer");
    }
    examTimer?.cancel();
  }

  @override
  void dispose() {
    cancelTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String hours = (minutesLeft ~/ 60).toString().length == 1
        ? "0${minutesLeft ~/ 60}"
        : (minutesLeft ~/ 60).toString();

    final String minutes = (minutesLeft % 60).toString().length == 1
        ? "0${minutesLeft % 60}"
        : (minutesLeft % 60).toString();
    hours = hours == "00" ? "" : hours;

    final String seconds = secondsLeft < 10 ? "0$secondsLeft" : "$secondsLeft";
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.5, vertical: 3.5),
      child: Text(
        hours.isEmpty ? "$minutes:$seconds" : "$hours:$minutes:$seconds",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: UiUtils.getColorScheme(context).background,
        ),
      ),
    );
  }
}
