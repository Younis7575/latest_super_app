import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/fitness_controller/ReminderController.dart';
import 'package:intl/intl.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/screens/set_reminder_screen.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:get/get.dart';

class ReminderScreen extends StatelessWidget {
  // Instantiate ReminderController with GetX
  final ReminderController controller = Get.put(ReminderController());

  List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget(
        'Daily Reminders',
        context: context,
        actions: [
          IconButton(
            onPressed: () async {
              bool? res = await SetReminderScreen().launch(context);
              if (res == true) {
                controller.init(); // Reload the reminders after setting one
              }
            },
            icon: Icon(Icons.add, color: primaryColor),
          ),
        ],
      ),
      body: Obx(() {
        // Check if the reminders list is empty
        return controller.mRemindList.isNotEmpty
            ? AnimatedListView(
          shrinkWrap: true,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          itemCount: controller.mRemindList.length,
          itemBuilder: (context, index) {
            var reminder = controller.mRemindList[index];
            DateTime? duration = DateTime.parse(reminder.duration.validate());
            String formattedTime = DateFormat.jm().format(duration);

            return Container(
              margin: EdgeInsets.only(bottom: 16),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              // decoration: appStore.isDarkMode
              //     ? boxDecorationWithRoundedCorners(borderRadius: radius(12))
              //     : boxDecorationRoundedWithShadow(12, spreadRadius: 0, blurRadius: 6, shadowColor: Colors.grey.shade200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(reminder.title.validate(), style: boldTextStyle(size: 18)),
                      Container(
                        child: Icon(MaterialCommunityIcons.delete_outline),
                      ).paddingAll(4).onTap(() {
                        controller.removeReminder(reminder);
                      }),
                    ],
                  ),
                  6.height,
                  Text(
                    "${weekdays[reminder.week.toInt()]} $formattedTime | ${reminder.subTitle.validate()}",
                    style: secondaryTextStyle(),
                  ),
                ],
              ),
            );
          },
        )
            : Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(no_data_found,
                  // height: context.height() * 0.2, width: context.width() * 0.4
              ),
              16.height,
              Text('No notifications found', style: boldTextStyle()),
            ],
          ),
        );
      }),
    );
  }
}
