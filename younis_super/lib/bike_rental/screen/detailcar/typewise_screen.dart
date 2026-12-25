// ignore_for_file: empty_catches, prefer_typing_uninitialized_variables
import 'dart:convert';
import 'package:fuodz/bike_rental/model/typecar_modal.dart';
import 'package:fuodz/bike_rental/screen/detailcar/cardetails_screen.dart';
import 'package:fuodz/bike_rental/utils/common.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/common_ematy.dart';
import '../../utils/config.dart';
import '../../utils/fontfameli_model.dart';
 
class ColorController extends GetxController {
  var bgcolor = Colors.white.obs; // Example default background color
  var whiteblackcolor = Colors.black.obs; // Example default text color
  var greycolor = Colors.grey.obs; // Example default grey color
  var carColor = Colors.white.obs; // Example car color

  // You can add methods to update these colors as needed
  void updateBackgroundColor(Color color) {
    bgcolor.value = color;
  }

  Color get getbgcolor => bgcolor.value;
  Color get getwhiteblackcolor => whiteblackcolor.value;
  Color get getgreycolor => greycolor.value;
  Color get getCarColor => carColor.value;
}

class TypeWiseScreen extends StatefulWidget {
  final String typeId;
  final String typeCar;
  const TypeWiseScreen({super.key, required this.typeId, required this.typeCar});

  @override
  State<TypeWiseScreen> createState() => _TypeWiseScreenState();
}

class _TypeWiseScreenState extends State<TypeWiseScreen> {
  late String finalId;
  bool isLoading = true;
  TypeModal? tCar;
  final ColorController colorController = Get.put(ColorController());

  Future typeCar(lats, longs, uid, cityId) async {
    Map body = {
      "type_id": widget.typeId,
      "lats": lats,
      "longs": longs,
      "uid": uid,
      "cityid": cityId,
    };
    try {
      var response = await http.post(
        Uri.parse(Config.baseUrl + Config.typeWise),
        body: jsonEncode(body),
        headers: {
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        setState(() {
          tCar = typeModalFromJson(response.body);
          isLoading = false;
        });
        var data = jsonDecode(response.body.toString());
        return data;
      }
    } catch (e) {}
  }

  var currencies;
  Future getvalidate() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    var id = jsonDecode(sharedPreferences.getString('UserLogin')!);
    var lat = jsonDecode(sharedPreferences.getString('lats') ?? '0.0');
    var long = jsonDecode(sharedPreferences.getString('longs') ?? '0.0');
    var dId = sharedPreferences.getString('lId');
    currencies = jsonDecode(sharedPreferences.getString('bannerData')!);
    typeCar(lat, long, id['id'], dId);
  }

  @override
  void initState() {
    getvalidate();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorController.getbgcolor,
      appBar: AppBar(
        backgroundColor: colorController.getbgcolor,
        iconTheme: IconThemeData(color: colorController.getwhiteblackcolor),
        elevation: 0,
        centerTitle: true,
        title: isLoading
            ? const SizedBox()
            : Text(
                widget.typeCar,
                style: TextStyle(
                  fontFamily: FontFamily.europaBold,
                  fontSize: 15,
                  color: colorController.getwhiteblackcolor,
                ),
              ),
      ),
      body: isLoading
          ? loader()
          : Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Expanded(
                    child: tCar!.featureCar.isNotEmpty
                        ? ListView.builder(
                            itemCount: tCar?.featureCar.length,
                            shrinkWrap: true,
                            scrollDirection: Axis.vertical,
                            itemBuilder: (context, index) {
                              return InkWell(
                                onTap: () {
                                  Get.to(CarDetailsScreen(
                                      id: tCar!.featureCar[index].id,
                                      currency: '\$'));
                                },
                                child: Container(
                                  height: 250,
                                  width: Get.size.width,
                                  margin: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: colorController.getCarColor,
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        height: 204,
                                        width: Get.width,
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            image: DecorationImage(
                                                image: NetworkImage(
                                                    '${Config.imgUrl}${tCar?.featureCar[index].carImg.toString().split("\$;").elementAt(0)}'),
                                                fit: BoxFit.cover)),
                                        child: Stack(
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    const BorderRadius.vertical(
                                                        bottom:
                                                            Radius.circular(20)),
                                                gradient: LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  stops: const [0.6, 0.8, 1.5],
                                                  colors: [
                                                    Colors.transparent,
                                                    Colors.black
                                                        .withOpacity(0.9),
                                                    Colors.black
                                                        .withOpacity(0.9),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: 10,
                                              left: 10,
                                              right: 10,
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.spaceBetween,
                                                children: [
                                                  blurTitle(
                                                      title: tCar!
                                                          .featureCar[index]
                                                          .carTitle,
                                                      context: context),
                                                  blurRating(
                                                      rating: tCar!
                                                          .featureCar[index]
                                                          .carRating,
                                                      color: Colors.black,
                                                      context: context),
                                                ],
                                              ),
                                            ),
                                            Positioned(
                                              left: 20,
                                              right: 20,
                                              bottom: 10,
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                      tCar!.featureCar[index]
                                                          .carNumber,
                                                      style: const TextStyle(
                                                          fontFamily: FontFamily.europaBold,
                                                          color: Colors.white)),
                                                  Text(
                                                      '${currencies['currency']}${tCar!.featureCar[index].carRentPrice}',
                                                      style: const TextStyle(
                                                          fontFamily: FontFamily.europaBold,
                                                          color: Colors.white)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          carTool(
                                              image: 'assets/engine.png',
                                              title:
                                                  '${tCar!.featureCar[index].engineHp} ${'hp'.tr}'),
                                          carTool(
                                              image: 'assets/manual-gearbox.png',
                                              title: tCar!.featureCar[index]
                                                          .carGear ==
                                                      '0'
                                                  ? 'Automatic'.tr
                                                  : 'Manual'.tr),
                                          carTool(
                                              image: 'assets/petrol.png',
                                              title: tCar!.featureCar[index]
                                                          .fuelType ==
                                                      '0'
                                                  ? 'Petrol'.tr
                                                  : tCar!.featureCar[index]
                                                              .fuelType ==
                                                          '1'
                                                      ? 'Diesel'.tr
                                                      : tCar!.featureCar[index]
                                                                  .fuelType ==
                                                              '2'
                                                          ? 'Electric'.tr
                                                          : tCar!.featureCar[index]
                                                                      .fuelType ==
                                                                  '3'
                                                              ? 'CNG'.tr
                                                              : 'Petrol & CNG'.tr),
                                          carTool(
                                              image: 'assets/seat.png',
                                              title:
                                                  '${tCar!.featureCar[index].totalSeat} ${'Seats'.tr}'),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          )
                        : ematyCar(
                            title: 'Type Car'.tr,
                            colors: colorController.getwhiteblackcolor),
                  ),
                ],
              ),
            ),
    );
  }

  Widget carTool({required String image, required String title}) {
    return Row(
      children: [
        Image.asset(image,
            height: 20, width: 20, color: colorController.getwhiteblackcolor),
        const SizedBox(width: 4),
        Text(title,
            style: TextStyle(
                fontFamily: FontFamily.europaWoff,
                color: colorController.getwhiteblackcolor,
                fontSize: 13)),
      ],
    );
  }
}
