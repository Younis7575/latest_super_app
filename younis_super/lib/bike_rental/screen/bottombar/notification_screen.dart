import 'dart:convert';
import 'package:fuodz/bike_rental/utils/Colors.dart';
import 'package:fuodz/bike_rental/utils/common_ematy.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:fuodz/bike_rental/utils/fontfameli_model.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/notificationlist_modal.dart';
import '../../utils/App_content.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import '../../utils/common.dart';




class NotificationController extends GetxController {
  NotificatonListModal? notificatonListModal;
  bool loading = true;

  Future<void> fetchNotifications(String? uid) async {
    Map body = {
      "uid": uid,
    };
    try {
      var response = await http.post(
        Uri.parse(Config.baseUrl + Config.notificationList),
        body: jsonEncode(body),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        notificatonListModal = notificatonListModalFromJson(response.body);
        loading = false;
      } else {
        // Handle error
        loading = false;
      }
      update();
    } catch (e) {
      // Handle error
      loading = false;
    }
  }

  Future<void> validate(String? uid) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    var id = uid == "0" ? "0" : jsonDecode(preferences.getString('UserLogin').toString());
    fetchNotifications(uid == "0" ? "0" : id['id']);
  }
}


 

class NotificationScreen extends StatelessWidget {
  final String? uid;
  final NotificationController notificationController = Get.put(NotificationController());

  NotificationScreen({super.key, this.uid}) {
    // Initialize and validate notifications
    notificationController.validate(uid);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NotificationController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: PaintColor.bgColor,
          appBar: AppBar(
            backgroundColor: PaintColor.appBarColor,
            elevation: 0,
            leading: GestureDetector(
              onTap: () => Get.back(),
              child: Icon(Icons.arrow_back, color:PaintColor.iconColor2,),
            ),
            centerTitle: true,
            title: Text(
              'Notifications'.tr,
              style: TextStyle(
                fontSize: 18,
                fontFamily: FontFamily.europaBold,
                color: PaintColor.textColor,
              ),
            ),
          ),
          body: controller.loading
              ? loader() // Assuming you have a loader widget
              : controller.notificatonListModal!.notificationData.isEmpty
                  ? ematy(title: 'Notifications'.tr) // Assuming you have an ematy widget
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shrinkWrap: true,
                        itemCount: controller.notificatonListModal!.notificationData.length,
                        separatorBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Divider(color: greyScale, indent: 3, endIndent: 3),
                          );
                        },
                        itemBuilder: (context, index) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Container(
                                    height: 48,
                                    width: 48,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: greyScale.withOpacity(0.40)),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Image.asset(Appcontent.notification, color: PaintColor.iconColor2,),
                                    ),
                                  ),
                                  title: Text(
                                    controller.notificatonListModal!.notificationData[index].title,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontFamily: FontFamily.europaBold,
                                      color: PaintColor.iconColor2,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        controller.notificatonListModal!.notificationData[index].description,
                                        style: TextStyle(fontSize: 15, fontFamily: FontFamily.europaWoff, color: greyScale),
                                      ),
                                      const SizedBox(height: 5),
                                      Row(
                                        children: [
                                          Image.asset(Appcontent.clock, height: 16, width: 16, color: greyScale),
                                          const SizedBox(width: 8),
                                          Text(
                                            DateFormat.yMd().add_jm().format(
                                              DateTime.parse(controller.notificatonListModal!.notificationData[index].datetime.toString()),
                                            ),
                                            style: TextStyle(fontSize: 12, fontFamily: FontFamily.europaWoff, color: PaintColor.textColor),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
        );
      },
    );
  }
}
