import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:fuodz/fitness/components/count_down_progress_indicator1.dart';
import 'package:fuodz/fitness/screens/youtube_player_screen.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/list_extensions.dart';
import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/models/exercise_detail_response.dart';
import 'package:fuodz/fitness/extensions/time_formatter.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/models/models.dart';
import 'chewie_screen.dart';
import 'package:get/get.dart';

class ExerciseDurationController extends GetxController {
  late FlutterTts flutterTts;
  late Workout _workout;

  RxInt rep = 0.obs;
  RxInt timeLeft = 0.obs;
  RxBool isFinished = false.obs;

  List<String> mExTime = [];
  List<String> mRestTime = [];

  @override
  void onInit() {
    super.onInit();
    flutterTts = FlutterTts();
    flutterTts.awaitSpeakCompletion(true);
  }

  void initialize(ExerciseDetailResponse exerciseModel) {
    exerciseModel.data!.sets!.forEach((element) {
      mExTime.add(element.time.toString());
      mRestTime.add(element.rest.toString());
    });

    Tabata tabata = Tabata(
      sets: 1,
      reps: exerciseModel.data!.sets!.length,
      startDelay: Duration(seconds: 3),
      exerciseTime: mExTime,
      restTime: mRestTime,
      breakTime: Duration(seconds: 60),
      status: exerciseModel.data!.based == "reps" ? "reps" : "second",
    );

    _workout = Workout(tabata, _onWorkoutChanged);
    _start();
  }

  void _onWorkoutChanged() {
    if (_workout.step == WorkoutState.finished) {
      isFinished.value = true;
    }
    rep.value = _workout.rep;
    timeLeft.value = _workout.timeLeft.inSeconds; // Update time left in seconds
  }

  void _start() {
    _workout.start();
  }

  @override
  void onClose() {
    _workout.dispose();
    super.onClose();
  }
}

class ExerciseDurationScreen1 extends StatelessWidget {
  static String tag = '/ExerciseDurationScreen';
  final ExerciseDetailResponse? mExerciseModel;

  ExerciseDurationScreen1(this.mExerciseModel);

  @override
  Widget build(BuildContext context) {
    final ExerciseDurationController controller = Get.put(ExerciseDurationController());
    controller.initialize(mExerciseModel!);

    return Scaffold(
      appBar: AppBar(title: Text(mExerciseModel!.data!.title.validate())),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                mExerciseModel!.data!.videoUrl.validate().contains("https://youtu")
                    ? AspectRatio(
                  aspectRatio: 12 / 7,
                  child: YoutubePlayerScreen(
                    url: mExerciseModel!.data!.videoUrl.validate(),
                    img: mExerciseModel!.data!.exerciseImage.validate(),
                  ),
                )
                    : ChewieScreen(mExerciseModel!.data!.videoUrl.validate(), mExerciseModel!.data!.exerciseImage.validate()).center(),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Obx(() => Text('${controller.rep.value}/${mExerciseModel!.data!.sets!.length}', style: boldTextStyle(size: 18))),
                        Text( "Sets", style: secondaryTextStyle()),
                      ],
                    ),
                    Column(
                      children: [
                        Obx(() => controller.rep.value >= 1
                            ? mSetText(mExerciseModel!.data!.based == "reps"
                            ? mExerciseModel!.data!.sets![controller.rep.value - 1].reps.toString()
                            : mExerciseModel!.data!.sets![controller.rep.value - 1].time.toString())
                            : mSetText("-")),
                        Text(mExerciseModel!.data!.based == "reps" ?  "Reps" :  "Second", style: secondaryTextStyle()),
                      ],
                    ),
                  ],
                ).paddingSymmetric(horizontal: 16),
                const SizedBox(height: 50),
                Obx(() => Container(
                  child: FittedBox(child: Text(formatTime1(Duration(seconds: controller.timeLeft.value)), style: boldTextStyle(size: 110))),
                )),
                const SizedBox(height: 16),
              ],
            ),
          ],
        ).center(),
      ),
    );
  }

  Widget mSetText(String value) {
    return Text(value, style: boldTextStyle(size: 18)).center();
  }
}
