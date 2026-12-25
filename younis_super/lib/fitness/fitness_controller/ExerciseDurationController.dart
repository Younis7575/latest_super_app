import 'package:fuodz/fitness/fitness_controller/CountDownController.dart';
import 'package:get/get.dart';
import 'package:flutter_tts/flutter_tts.dart';

class ExerciseDurationController extends GetxController {
  final CountDownController countDownController = CountDownController();
  Duration? duration;
  late FlutterTts flutterTts;

  @override
  void onInit() {
    super.onInit();
    flutterTts = FlutterTts();
  }

  void init(String durationString) {
    duration = parseDuration(durationString);
  }

  Duration parseDuration(String durationString) {
    List<String> components = durationString.split(':');
    int hours = int.parse(components[0]);
    int minutes = int.parse(components[1]);
    int seconds = int.parse(components[2]);
    return Duration(hours: hours, minutes: minutes, seconds: seconds);
  }
}
