// ignore_for_file: prefer_const_constructors, prefer_typing_uninitialized_variables
import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:convert';
import 'package:fuodz/bike_rental/model/dashboard_modal.dart';
import 'package:fuodz/bike_rental/screen/addcar_screens/Listcar_screen.dart';
import 'package:fuodz/bike_rental/screen/addcar_screens/addcar_screen.dart';
import 'package:fuodz/bike_rental/screen/addcar_screens/mybooking_screen.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'package:fuodz/bike_rental/utils/App_content.dart';
import 'package:fuodz/bike_rental/utils/Colors.dart';
import 'package:fuodz/bike_rental/utils/Dark_lightmode.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:fuodz/bike_rental/utils/fontfameli_model.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/common.dart';
import '../addcar_screens/withdraw_screen.dart';
import 'notification_screen.dart';



class CarInfoController extends GetxController {
  var isLoading = true.obs;
  var dashboardModal;
  var uid = ''.obs;
  var admin = {}.obs;
  var name = {}.obs;
  var data;
  var data1;

  List<String> img = [
    Appcontent.add,
    Appcontent.carGallery,
    Appcontent.payout,
    Appcontent.carList,
  ];
  List<String> title = [
    'Add Car'.tr,
    'My Booking'.tr,
    'Payout'.tr,
    'List Car'.tr,
  ];

  @override
  void onInit() {
    super.onInit();
    save();
  }

  Future<void> save() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String user = preferences.getString("Usertype") ?? "";
    user == "ADMIN"
        ? data1 = preferences.getString('AdminLogin')!
        : data = preferences.getString('UserLogin')!;
    user == "ADMIN"
        ? admin.value = data1.toString().isNotEmpty
            ? jsonDecode(data1)
            : {}
        : name.value = data.toString().isNotEmpty
            ? jsonDecode(data)
            : {};

    uid.value = user == "ADMIN" ? "0" : name['id'];
    await dashboard(uid.value);
  }

  Future<void> dashboard(String uId) async {
    Map body = {"uid": uId};
    try {
      var response = await http.post(
        Uri.parse(Config.baseUrl + Config.dashboard),
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        dashboardModal = dashboardModalFromJson(response.body);
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logOutAdmin() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    preferences.setString('AdminLogin', '');
    preferences.setString('Usertype', '');
    preferences.setString('UserLogin', '');
    uid.value = '';
    await preferences.clear();
  }
}

class CarInfoScreen extends StatelessWidget {
  const CarInfoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final CarInfoController controller = Get.put(CarInfoController());

    return Scaffold(
      backgroundColor: SuperLook.raised,
      floatingActionButton: FloatingActionButton(
        backgroundColor: SuperLook.raised,
        onPressed: () {
          controller.uid.value == "0" ? controller.logOutAdmin() : Get.back();
        },
        child: Icon(controller.uid.value == "0" ? Icons.logout : Icons.arrow_back),
      ),
      body: SafeArea(
        child: Obx(() {
          return Column(
            children: [
              controller.uid.value == "0"
                  ? ListTile(
                      leading: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: greyScale,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text('A', style: TextStyle(fontSize: 18, color: Colors.white, fontFamily: FontFamily.europaBold)),
                        ),
                      ),
                      title: Text(Safe.str(controller.admin['username']), style: TextStyle(fontSize: 18, color: Colors.white, fontFamily: FontFamily.europaBold)),
                      subtitle: Text(Safe.str(controller.admin['mobile']), style: TextStyle(fontSize: 12, color: greyScale, fontFamily: FontFamily.europaWoff)),
                      trailing: InkWell(
                        onTap: () {
                          Get.to(NotificationScreen(uid: controller.uid.value == "0" ? "0" : controller.name['id']));
                        },
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: SuperLook.raised,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(7),
                            child: Image.asset(Appcontent.notification, color: Colors.white),
                          ),
                        ),
                      ),
                    )
                  : ListTile(
                      leading: controller.isLoading.value
                          ? SizedBox()
                          : controller.name['profile_pic'] == null
                              ? CircleAvatar(
                                  maxRadius: 20,
                                  backgroundImage: AssetImage(Appcontent.profile),
                                )
                              : CircleAvatar(
                                  maxRadius: 20,
                                  backgroundImage: NetworkImage('${Config.imgUrl}${controller.name['profile_pic']}'),
                                ),
                      title: controller.isLoading.value ? SizedBox() : Text(Safe.str(controller.name['name']), style: TextStyle(fontSize: 18, color: Colors.white, fontFamily: FontFamily.europaBold)),
                      subtitle: controller.isLoading.value ? SizedBox() : Text(Safe.str(controller.name['email']), style: TextStyle(fontSize: 12, color: greyScale, fontFamily: FontFamily.europaWoff)),
                      trailing: InkWell(
                        onTap: () {
                          Get.to(NotificationScreen(uid: controller.uid.value == "0" ? "0" : controller.name['id']));
                        },
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: SuperLook.raised,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(7),
                            child: Image.asset(Appcontent.notification, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
              SizedBox(
                height: 130,
                child: ListView.builder(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(top: 13, bottom: 15),
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.img.length,
                  itemBuilder: (context, index) {
                    return InkWell(
                      onTap: () {
                        if (index == 0) {
                          Get.to(AddCarScreen(uid: controller.uid.value == "0" ? "0" : controller.name['id']));
                        } else if (index == 1) {
                          Get.to(MyBookScreen(uid: controller.uid.value == "0" ? "0" : controller.name['id'], dollarSign: controller.dashboardModal?.currency));
                        } else if (index == 2) {
                          Get.to(payout_screen(earning: double.parse(controller.dashboardModal!.reportData[3].reportData.toString()), minimum: controller.dashboardModal!.reportData[5].reportData));
                        } else if (index == 3) {
                          Get.to(ListCarScreen(uid: controller.uid.value == "0" ? "0" : controller.name['id']));
                        }
                      },
                      child: Column(
                        children: [
                          Container(
                            height: 70,
                            width: 70,
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: SuperLook.raised,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Image.asset(controller.img[index], color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(controller.title[index], style: const TextStyle(fontSize: 12, color: Colors.white, fontFamily: FontFamily.europaBold)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: Container(
                  height: Get.height,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Obx(() {
                    return controller.isLoading.value
                        ? loader()
                        : Column(
                            children: [
                              GridView.builder(
                                itemCount: controller.dashboardModal?.reportData.length,
                                padding: const EdgeInsets.only(top: 10, left: 5, right: 5),
                                shrinkWrap: true,
                                scrollDirection: Axis.vertical,
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisExtent: 130),
                                itemBuilder: (context, index) {
                                  return InkWell(
                                    onTap: () {
                                      if (index == 0) {
                                        Get.to(ListCarScreen(uid: controller.uid.value));
                                      } else if (index == 1 || index == 2) {
                                        Get.to(MyBookScreen(uid: controller.uid.value, dollarSign: controller.dashboardModal?.currency));
                                      } else if (index == 4) {
                                        Get.to(payout_screen(earning: double.parse(controller.dashboardModal!.reportData[3].reportData.toString()), minimum: controller.dashboardModal!.reportData[5].reportData));
                                      }
                                    },
                                    child: Container(
                                      width: Get.size.width,
                                      margin: EdgeInsets.symmetric(vertical: 5, horizontal: 5),
                                      decoration: ShapeDecoration(color: SuperLook.raised, shape: CutBorder(cut: 16)),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(controller.dashboardModal!.reportData[index].title.toString(), style: TextStyle(color: Colors.white, fontSize: 14)),
                                          SizedBox(height: 10),
                                          Text(controller.dashboardModal!.reportData[index].reportData.toString(), style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: FontFamily.europaBold)),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                  }),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
