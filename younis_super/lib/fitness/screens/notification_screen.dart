import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/notification_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'package:get/get.dart';
import '../fitness_controller/notification_controller.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NotificationController controller = Get.put(NotificationController());  

    return Scaffold(
            backgroundColor: PaintColor.bgColor,
      appBar: appBarWidget( "Notifications", context: context),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());  
        }

        if (controller.notificationList.isNotEmpty) {
          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: controller.notificationList.length,
            itemBuilder: (context, i) {
              NotificationData mNotification = controller.notificationList[i];
              return Container(
                // decoration: appStore.isDarkMode
                //     ? boxDecorationWithRoundedCorners(
                //     backgroundColor: cardDarkColor, borderRadius: radius(16))
                //     : boxDecorationRoundedWithShadow(16),
                padding: EdgeInsets.all(12),
                margin: EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        mNotification.data!.image.isEmptyOrNull
                            ? Container(
                          width: 55,
                          height: 55,
                          decoration: boxDecorationWithRoundedCorners(
                            borderRadius: radius(10),
                            backgroundColor: primaryOpacity,
                          ),
                          child: Text(
                            mNotification.data!.subject!.isNotEmpty
                                ? mNotification.data!.subject![0].toUpperCase()
                                : '',
                            style: boldTextStyle(color: primaryColor, size: 24),
                          ).center(),
                        )
                            : cachedImage(
                            mNotification.data!.image.toString(),
                            width: 55,
                            height: 55,
                            fit: BoxFit.fill).cornerRadiusWithClipRRect(10),
                        SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 2),
                            Text(
                              mNotification.data!.subject.validate().capitalizeFirstLetter(),
                              style: boldTextStyle(),
                            ),
                            SizedBox(height: 2),
                            Text(
                              mNotification.data!.message.validate(),
                              style: secondaryTextStyle(color: textColor),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ).expand(),
                      ],
                    ),
                    SizedBox(height: 5),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(mNotification.createdAt.validate(), style: secondaryTextStyle(size: 12)),
                          SizedBox(width: 4),
                          if (mNotification.readAt.isEmptyOrNull)
                            Icon(Icons.circle, size: 8, color: GreenColor),
                        ],
                      ),
                    ),
                  ],
                ),
              ).onTap(() {
                if (mNotification.readAt.isEmptyOrNull) {
                  controller.updateNotificationStatus(mNotification.id.toString());
                }
              });
            },
          );
        }

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(no_data_found, ),
            SizedBox(height: 16),
            Text( "NotificationEmpty", style: boldTextStyle()),
          ],
        ).center();
      }),
    );
  }
}
