import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:fuodz/fitness/fitness_controller/ExerciseDurationController.dart';
import 'package:fuodz/fitness/screens/youtube_player_screen.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/models/exercise_detail_response.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import '../components/count_down_progress_indicator.dart';
import 'chewie_screen.dart';



import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:fuodz/fitness/screens/youtube_player_screen.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/models/exercise_detail_response.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'chewie_screen.dart';
import 'package:get/get.dart';

class ExerciseDurationScreen extends StatelessWidget {
  static String tag = '/ExerciseDurationScreen';
  final ExerciseDetailResponse? mExerciseModel;
  final ExerciseDurationController controller = Get.put(ExerciseDurationController());

  ExerciseDurationScreen(this.mExerciseModel) {
    // Initialize the controller with the exercise duration
    controller.init(mExerciseModel!.data!.duration.validate());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget(mExerciseModel!.data!.title.validate(), context: context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            mExerciseModel!.data!.videoUrl.validate().contains("https://youtu")
                ? AspectRatio(
                aspectRatio: 12 / 7,
                child: YoutubePlayerScreen(
                  url: mExerciseModel!.data!.videoUrl.validate(),
                  img: mExerciseModel!.data!.exerciseImage.validate(),
                ))
                : ChewieScreen(mExerciseModel!.data!.videoUrl.validate(), mExerciseModel!.data!.exerciseImage.validate()).center(),
            SizedBox(height: 34),
            SizedBox(
              height: 150,
              // width: context.width(),
              child: CountDownProgressIndicator(
                // controller: controller.countDownController,
                strokeWidth: 15,
                valueColor: primaryColor,
                backgroundColor: primaryOpacity,
                initialPosition: 0,
                duration: mExerciseModel!.data!.duration.isEmptyOrNull ? mExerciseModel!.data!.duration!.toInt() : controller.duration!.inSeconds,
                timeFormatter: (seconds) {
                  return Duration(seconds: seconds).toString().split('.')[0].padLeft(8, '0');
                },
                text: 'mm:ss',
                // onComplete: () {
                //   // toast("done");
                // },
              ),
            ).center(),
            SizedBox(height: 34),
          ],
        ).center(),
      ),
    );
  }
}
