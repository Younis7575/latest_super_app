// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, sort_child_properties_last, camel_case_types, prefer_typing_uninitialized_variables, empty_catches
import 'dart:convert';
import 'package:fuodz/bike_rental/model/recommendCar_modal.dart';
import 'package:fuodz/bike_rental/screen/detailcar/cardetails_screen.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'package:fuodz/bike_rental/controller/favorite_controller.dart';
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
import 'package:shimmer/shimmer.dart'; 



class recommendScreen extends StatefulWidget {
  final String title;
  const recommendScreen({super.key, required this.title});

  @override
  State<recommendScreen> createState() => _recommendScreenState();
}

class _recommendScreenState extends State<recommendScreen> {
  final FavoriteController favoriteController = Get.find();
  // late ColorNotifire notifire;

  Future<void> getDarkModePreviousState() async {
    final prefs = await SharedPreferences.getInstance();
    bool? previousState = prefs.getBool("setIsDark");
    // // notifire.setIsDark = previousState ?? false;
  }

  @override
  void initState() {
    super.initState();
    getValidate();
    getDarkModePreviousState();
    // favoriteController.changeShimmer();
  }

  ViewPopularModal? viewPopularModal;
  bool isLoading = true;

  Future<void> viewFeature(String uid, double lats, double longs, String city) async {
    Map body = {
      "uid": uid,
      "lats": lats.toString(),
      "longs": longs.toString(),
      "cityid": city,
    };

    try {
      var response = await http.post(
        Uri.parse(Config.baseUrl + Config.viewPopular),
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode == 200) {
        viewPopularModal = viewPopularModalFromJson(response.body);
        isLoading = false;
        favoriteController.update(); // Notify GetX to update UI
      }
    } catch (e) {
      // Handle the error
    }
  }

  Future<void> getValidate() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    var userId = jsonDecode(sharedPreferences.getString('UserLogin')!);
    var lats = jsonDecode(sharedPreferences.getString('lats') ?? '0.0');
    var longs = jsonDecode(sharedPreferences.getString('longs') ?? '0.0');
    var cityId = sharedPreferences.getString('lId');
    await viewFeature(userId['id'], lats, longs, cityId ?? '');
  }

  @override
  Widget build(BuildContext context) {
    // notifire = Get.put(ColorNotifire()); 
    return Scaffold(
      backgroundColor:  PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor:  PaintColor.bgColor,
        elevation: 0,
        centerTitle: true,
        leading: InkWell(
          onTap: () {
            Get.back();
          },
          child: Container(
            height: 40,
            width: 40,
            alignment: Alignment.center,
            padding: EdgeInsets.all(12),
            child: Image.asset(Appcontent.back, color:   PaintColor.textColor),
          ),
        ),
        title: Text(
          widget.title,
          style: TextStyle(
            fontFamily: FontFamily.europaBold,
            fontSize: 15,
            color:   PaintColor.textColor,
          ),
        ),
      ),
      body: GetBuilder<FavoriteController>(builder: (controller) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: isLoading ? 0 : viewPopularModal?.recommendCar.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    return isLoading
                        ? availableCarShimmer()
                        : InkWell(
                            onTap: () {
                              Get.to(
                                CarDetailsScreen(
                                  id: viewPopularModal!.recommendCar[index].id,
                                  currency: viewPopularModal!.currency,
                                ),
                              );
                            },
                            child: Container(
                              height: 160,
                              width: Get.size.width,
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              margin: EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                children: [
                                  SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Container(
                                        height: 90,
                                        width: 140,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(10),
                                          image: DecorationImage(
                                            image: NetworkImage(Config.imgUrl + viewPopularModal!.recommendCar[index].carImg),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              viewPopularModal!.recommendCar[index].carTitle,
                                              style: TextStyle(
                                                fontFamily: FontFamily.europaBold,
                                                fontSize: 15,
                                                color:   PaintColor.textColor,
                                              ),
                                            ),
                                            SizedBox(height: 5),
                                            Row(
                                              children: [
                                                Text(
                                                  viewPopularModal!.recommendCar[index].carTypeTitle,
                                                  style: TextStyle(
                                                    fontFamily: FontFamily.europaBold,
                                                    fontSize: 15,
                                                    color: greyScale1,
                                                  ),
                                                ),
                                                Spacer(),
                                                Image.asset(Appcontent.star1, height: 16),
                                                SizedBox(width: 5),
                                                Text(
                                                  viewPopularModal!.recommendCar[index].carRating,
                                                  style: TextStyle(
                                                    fontFamily: FontFamily.europaWoff,
                                                    color: greyScale1,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 5),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  viewPopularModal!.recommendCar[index].carNumber,
                                                  style: TextStyle(
                                                    fontFamily: FontFamily.europaBold,
                                                    fontSize: 15,
                                                    color:   PaintColor.textColor,
                                                  ),
                                                ),
                                                Text(
                                                  "${viewPopularModal?.currency}${viewPopularModal?.recommendCar[index].carRentPrice}/${viewPopularModal?.recommendCar[index].priceType == '1' ? 'hr' : 'days'}",
                                                  style: TextStyle(
                                                    fontFamily: FontFamily.europaBold,
                                                    color:   PaintColor.textColor,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Divider(color: greyScale),
                                  SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      carTool(image: 'assets/engine.png', title: '${viewPopularModal!.recommendCar[index].engineHp} ${'hp'.tr}'),
                                      carTool(image: 'assets/manual-gearbox.png', title: viewPopularModal!.recommendCar[index].carGear == '1' ? 'Automatic'.tr : 'Manual'.tr),
                                      carTool(
                                        image: 'assets/petrol.png',
                                        title: viewPopularModal?.recommendCar[index].fuelType == '0'
                                            ? 'Petrol'.tr
                                            : viewPopularModal?.recommendCar[index].fuelType == '1'
                                                ? 'Diesel'.tr
                                                : viewPopularModal?.recommendCar[index].fuelType == '2'
                                                    ? 'Electric'.tr
                                                    : viewPopularModal?.recommendCar[index].fuelType == '3'
                                                        ? 'CNG'.tr
                                                        : 'Petrol & CNG'.tr,
                                      ),
                                      carTool(image: 'assets/seat.png', title: '${viewPopularModal?.recommendCar[index].totalSeat} ${'Seats'.tr}'),
                                    ],
                                  ),
                                ],
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color:  PaintColor.tranColor),
                                color:  PaintColor.tranColor,
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                          );
                  },
                ),
              )
            ],
          ),
        );
      }),
    );
  }

  Widget availableCarShimmer() {
    return Container(
      height: 175,
      width: Get.size.width,
      padding: EdgeInsets.symmetric(horizontal: 15),
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Shimmer.fromColors(
        child: Column(
          children: [
            SizedBox(height: 10),
            Row(
              children: [
                Container(
                  height: 90,
                  width: 140,
                  margin: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color:  PaintColor.tranColor,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 20,
                        width: double.infinity,
                        color:  PaintColor.tranColor,
                      ),
                      SizedBox(height: 5),
                      Container(
                        height: 20,
                        width: 80,
                        color:  PaintColor.tranColor,
                      ),
                      SizedBox(height: 5),
                      Container(
                        height: 20,
                        width: 100,
                        color:  PaintColor.tranColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Divider(color: greyScale),
            SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(
                  height: 20,
                  width: 40,
                  color:  PaintColor.tranColor,
                ),
                Container(
                  height: 20,
                  width: 40,
                  color:  PaintColor.tranColor,
                ),
                Container(
                  height: 20,
                  width: 40,
                  color:  PaintColor.tranColor,
                ),
                Container(
                  height: 20,
                  width: 40,
                  color:  PaintColor.tranColor,
                ),
              ],
            ),
          ],
        ),
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.white,
      ),
    );
  }

  Widget carTool({required String image, required String title}) {
    return Column(
      children: [
        Image.asset(image, height: 25),
        SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontFamily: FontFamily.europaWoff,
            fontSize: 10,
            color: greyScale1,
          ),
        ),
      ],
    );
  }
}
