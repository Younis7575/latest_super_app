import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:convert';
import 'package:fuodz/bike_rental/screen/detailcar/cardetails_screen.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'package:fuodz/bike_rental/controller/favorite_controller.dart';
import 'package:fuodz/bike_rental/utils/App_content.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:fuodz/bike_rental/model/recommendCar_modal.dart';
import 'package:fuodz/bike_rental/utils/Colors.dart';
import 'package:fuodz/bike_rental/utils/Dark_lightmode.dart';
import 'package:fuodz/bike_rental/utils/fontfameli_model.dart'; 

class AvailableCarScreen extends StatefulWidget {
  final String title;
  const AvailableCarScreen({super.key, required this.title});

  @override
  State<AvailableCarScreen> createState() => _AvailableCarScreenState();
}

class _AvailableCarScreenState extends State<AvailableCarScreen> {
  final FavoriteController favoriteController = Get.find();
  // late ColorNotifire notifire;
  bool isLoading = true;
  ViewPopularModal? viewPopularModal;

  @override
  void initState() {
    super.initState();
    getDarkModePreference();
    fetchCarData();
  }

  void getDarkModePreference() async {
    final prefs = await SharedPreferences.getInstance();
    bool? previousState = prefs.getBool("setIsDark");
    // notifire.setIsDark = previousState ?? false;
  }

  Future<void> fetchCarData() async {
    final SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    final id = jsonDecode(sharedPreferences.getString('UserLogin')!);
    final lats = jsonDecode(sharedPreferences.getString('lats') ?? '0.0');
    final long = jsonDecode(sharedPreferences.getString('longs') ?? '0.0');
    final dId = sharedPreferences.getString('lId');
    await viewFeature(Safe.str(id['id']), lats, long, dId ?? '');
  }

  Future<void> viewFeature(String uid, double lats, double longs, String city) async {
    Map body = {
      "uid": uid,
      "lats": lats.toString(),
      "longs": longs.toString(),
      "cityid": city,
    };
    try {
      final response = await http.post(
        Uri.parse(Config.baseUrl + Config.viewPopular),
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        setState(() {
          viewPopularModal = viewPopularModalFromJson(response.body);
          isLoading = false;
        });
      } else {
        // Handle error response
      }
    } catch (e) {
      // Handle exceptions
    }
  }

  @override
  Widget build(BuildContext context) {
    // notifire = Get.find<ColorNotifire>();
    return Scaffold(
      backgroundColor:  PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor:  PaintColor.bgColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Image.asset(Appcontent.back, color:   PaintColor.textColor),
          onPressed: () => Get.back(),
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
      body: GetBuilder<FavoriteController>(
        builder: (controller) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: viewPopularModal?.recommendCar.length ?? 0,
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
                              child: buildCarCard(index),
                            );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildCarCard(int index) {
    return Container(
      height: 160,
      width: Get.size.width,
      padding: EdgeInsets.symmetric(horizontal: 8),
      margin: EdgeInsets.symmetric(vertical: 8),
      decoration: ShapeDecoration(color: PaintColor.tranColor, shape: CutBorder(side: BorderSide(color:  PaintColor.tranColor), cut: 16)),
      child: Column(
        children: [
          SizedBox(height: 10),
          Row(
            children: [
              Container(
                height: 90,
                width: 140,
                decoration: ShapeDecoration(image: DecorationImage(
                    image: NetworkImage(Config.imgUrl + viewPopularModal!.recommendCar[index].carImg),
                    fit: BoxFit.cover,
                  ), shape: CutBorder(cut: 9)),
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
                          style: TextStyle(fontFamily: FontFamily.europaBold, fontSize: 15, color: greyScale1),
                        ),
                        Spacer(),
                        Image.asset(Appcontent.star1, height: 16),
                        SizedBox(width: 5),
                        Text(
                          viewPopularModal!.recommendCar[index].carRating,
                          style: TextStyle(fontFamily: FontFamily.europaWoff, color: greyScale1, fontSize: 13),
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
          buildCarTools(index),
        ],
      ),
    );
  }

  Widget buildCarTools(int index) {
    return Row(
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
    );
  }

  Widget carTool({required String image, required String title}) {
    return Row(
      children: [
        Image.asset(image, height: 20, width: 20, color:   PaintColor.textColor),
        SizedBox(width: 4),
        Text(
          title,
          style: TextStyle(fontFamily: FontFamily.europaWoff, color:   PaintColor.textColor, fontSize: 13),
        ),
      ],
    );
  }

  Widget availableCarShimmer() {
    return Container(
      height: 175,
      width: Get.size.width,
      padding: EdgeInsets.symmetric(horizontal: 15),
      margin: EdgeInsets.symmetric(vertical: 8),
      decoration: ShapeDecoration(color: Colors.grey[300], shape: CutBorder(cut: 9)),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: SuperLook.raised,
        child: Column(
          children: [
            SizedBox(height: 10),
            Row(
              children: [
                Container(
                  height: 90,
                  width: 140,
                  color: Colors.grey[200],
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 20,
                        width: 100,
                        color: Colors.grey[200],
                      ),
                      SizedBox(height: 5),
                      Row(
                        children: [
                          Container(
                            height: 15,
                            width: 50,
                            color: Colors.grey[200],
                          ),
                          Spacer(),
                          Container(
                            height: 15,
                            width: 20,
                            color: Colors.grey[200],
                          ),
                        ],
                      ),
                      SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: 15,
                            width: 100,
                            color: Colors.grey[200],
                          ),
                          Container(
                            height: 15,
                            width: 100,
                            color: Colors.grey[200],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Divider(color: Colors.grey),
            SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(height: 15, width: 50, color: Colors.grey[200]),
                Container(height: 15, width: 50, color: Colors.grey[200]),
                Container(height: 15, width: 50, color: Colors.grey[200]),
                Container(height: 15, width: 50, color: Colors.grey[200]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
