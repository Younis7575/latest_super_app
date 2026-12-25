// lib/controllers/countdown_controller.dart

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

class CountDownController1 extends GetxController {
  late AnimationController animationController;
  late FlutterTts flutterTts;

  var duration = 0;
  var initialPosition = 0;
  var isRunning = false;

  CountDownController1(int initialDuration, int initialPosition) {
    duration = initialDuration;
    initialPosition = initialPosition;

    flutterTts = FlutterTts();
    flutterTts.awaitSpeakCompletion(true);

    // animationController = AnimationController(
    //   duration: Duration(seconds: duration),
    //   vsync: this,
    // );

    animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _onComplete();
      }
    });
  }

  void start() {
    if (!isRunning) {
      animationController.forward(from: initialPosition.toDouble());
      isRunning = true;
    }
  }

  void pause() {
    animationController.stop(canceled: false);
    isRunning = false;
  }

  void resume() {
    animationController.forward();
    isRunning = true;
  }

  void restart({int? newDuration, required double initialPosition}) {
    if (newDuration != null) {
      duration = newDuration;
      animationController.duration = Duration(seconds: newDuration);
    }
    animationController.forward(from: initialPosition);
  }

  void countdown(int from) async {
    if (from == 10) await flutterTts.speak("10 seconds remaining");
    if (from == 3) await flutterTts.speak("3");
    if (from == 2) await flutterTts.speak("2");
    if (from == 1) await flutterTts.speak("1");
    if (from == 0) {
      await flutterTts.speak("Exercise done");
      _onComplete();
    }
  }

  void _onComplete() {
    // Logic when countdown completes
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}