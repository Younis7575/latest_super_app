import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/scroll_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/fitness_controller/ChatBotEmptyController.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:get/get.dart';

class ChatBotEmptyScreen extends StatelessWidget {
  final ChatBotEmptyController controller = Get.put(ChatBotEmptyController());
  final bool isScroll;

  ChatBotEmptyScreen({Key? key, required this.isScroll, required Null Function(dynamic value) onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ScrollController scrollController = ScrollController();

    if (isScroll) {
      scrollController.animToBottom(milliseconds: 100);
    }

    return SingleChildScrollView(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: isScroll ? 185 : 90),
      controller: scrollController,
      child: Obx(() {
        return Column(
          children: [
            Wrap(
              runSpacing: 16,
              children: List.generate(controller.questionList.length, (index) {
                return GestureDetector(
                  onTap: () {
                    controller.onQuestionTap(controller.questionList[index]);
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    // decoration: appStore.isDarkMode
                    //     ? boxDecorationWithRoundedCorners(borderRadius: radius(12))
                    //     : boxDecorationRoundedWithShadow(12, spreadRadius: 0, blurRadius: 6, shadowColor: Colors.grey.shade200),
                    child: Row(
                      children: [
                        2.width,
                        Text(controller.questionList[index], style: primaryTextStyle()).expand(),
                        16.width,
                        Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        );
      }),
    );
  }
}
