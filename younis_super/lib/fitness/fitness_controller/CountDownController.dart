import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_tts/flutter_tts.dart';

class CountDownController extends GetxController {
  late AnimationController _animationController;
  late FlutterTts flutterTts;

  RxInt remainingSeconds = 0.obs; // Observable for remaining seconds
  var onComplete;

  // Initialize with the duration and initial position
  void init(int duration, {int initialPosition = 0, Function? onComplete}) {
    remainingSeconds.value = duration;
    this.onComplete = onComplete;

    flutterTts = FlutterTts();
    flutterTts.awaitSpeakCompletion(true);

    // Animation Controller will be handled in the widget
  }

  void start(AnimationController animationController) {
    _animationController = animationController;
    _animationController.forward(from: 0);
  }

  void pause() {
    _animationController.stop(canceled: false);
  }

  void resume() {
    _animationController.forward();
  }

  void countdown(int from) async {
    if (from == 10) flutterTts.speak("10 seconds remaining");
    if (from == 3) flutterTts.speak("3");
    if (from == 2) flutterTts.speak("2");
    if (from == 1) flutterTts.speak("1");
    if (from == 0) {
      flutterTts.speak("Exercise done");
      onComplete?.call();
    }
  }
}
