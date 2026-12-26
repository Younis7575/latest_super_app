import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/fitness_controller/chat_message_controler.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/question_answer_model.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:get/get.dart';

class ChatMessageWidget extends StatelessWidget {
  final QuestionAnswerModel data;
  final ChatMessageController controller = Get.put(ChatMessageController()); // Initialize the controller

  ChatMessageWidget({
    required String answer,
    required this.data,
    required bool isLoading,
  }) {
    // Update the controller's state
    controller.answer.value = answer;
    controller.isLoading.value = isLoading;
  }

  @override
  Widget build(BuildContext context) {
    FlutterTts flutterTts = FlutterTts();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          margin: EdgeInsets.only(top: 3.0, bottom: 3.0, right: 16),
          decoration: boxDecorationDefault(
            // color: appStore.isDarkMode ? context.cardColor : context.dividerColor.withOpacity(0.4),
            boxShadow: defaultBoxShadow(blurRadius: 0, shadowColor: Colors.transparent),
            borderRadius: radiusOnly(bottomLeft: 16, topLeft: 16, topRight: 16),
          ),
          child: SelectableText(
            data.smartCompose.validate().isNotEmpty ? ': ${data.question.splitAfter('of ')}' : ' ${data.question}',
            style: primaryTextStyle(size: 14),
          ),
        ),
        Obx(() {
          if (controller.answer.isEmpty && controller.isLoading.value) {
            return Center(child: Loader());
          } else if (controller.answer.isNotEmpty && !controller.isLoading.value) {
            return Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    margin: EdgeInsets.only(top: 2, bottom: 4.0, left: 0, right: (500 * 0.14).toDouble()),
                    decoration: boxDecorationDefault(
                      color: SuperLook.raised,
                      boxShadow: defaultBoxShadow(blurRadius: 0, shadowColor: Colors.transparent),
                      borderRadius: radiusOnly(topLeft: 16, bottomRight: 16, topRight: 16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText('${controller.answer.value}', style: primaryTextStyle(size: 14, color: Colors.white)),
                        SizedBox(height: 8),
                        Text(
                          "${controller.answer.value.calculateReadTime().toStringAsFixed(1).toDouble().ceil()} min read",
                          style: secondaryTextStyle(color: Colors.white54, size: 12),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 25,
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: boxDecorationWithRoundedCorners(),
                        child: Icon(Icons.copy, size: 16, ),
                      ).onTap(() {
                        controller.answer.value.copyToClipboard();
                        toast("Copied To Clipboard");
                      }),
                    ],
                  ),
                ),
              ],
            );
          }
          return SizedBox();  
        }),
      ],
    );
  }
}
