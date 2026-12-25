 
import 'dart:convert';
import 'package:fuodz/bike_rental/model/brandCar_modal.dart';
import 'package:fuodz/bike_rental/utils/common_ematy.dart';
import 'package:fuodz/bike_rental/utils/common.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/Dark_lightmode.dart';
import '../../utils/config.dart';
import '../../utils/fontfameli_model.dart';
import 'cardetails_screen.dart';
 

class BrandWiseScreen extends StatelessWidget {
  final String brandId;
  final String brandCar;

  BrandWiseScreen({super.key, required this.brandId, required this.brandCar});

  final BrandWiseController controller = Get.put(BrandWiseController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: controller.bgColor,
      appBar: AppBar(
        backgroundColor: controller.bgColor,
        iconTheme: IconThemeData(color: controller.textColor),
        elevation: 0,
        centerTitle: true,
        title: Text(
          brandCar,
          style: TextStyle(
            fontFamily: FontFamily.europaBold,
            fontSize: 15,
            color: controller.textColor,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: Obx(
          () => controller.isLoading.value
              ? loader()
              : Column(
                  children: [
                    Expanded(
                      child: controller.bCar.value.featureCar.isNotEmpty
                          ? ListView.builder(
                              itemCount: controller.bCar.value.featureCar.length,
                              shrinkWrap: true,
                              scrollDirection: Axis.vertical,
                              itemBuilder: (context, index) {
                                return InkWell(
                                  onTap: () {
                                    Get.to(CarDetailsScreen(
                                      id: controller.bCar.value.featureCar[index].id,
                                      currency: '\$',
                                    ));
                                  },
                                  child: Container(
                                    height: 250,
                                    width: Get.size.width,
                                    margin: const EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: controller.cardColor,
                                    ),
                                    child: Column(
                                      children: [
                                        Container(
                                          height: 204,
                                          width: Get.width,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(20),
                                            image: DecorationImage(
                                              image: NetworkImage('${Config.imgUrl}${controller.bCar.value.featureCar[index].carImg}'),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          child: Stack(
                                            children: [
                                              Container(
                                                decoration: BoxDecoration(
                                                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    stops: const [0.6, 0.8, 1.5],
                                                    colors: [
                                                      Colors.transparent,
                                                      Colors.black.withOpacity(0.9),
                                                      Colors.black.withOpacity(0.9),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              Positioned(
                                                top: 10,
                                                left: 10,
                                                right: 10,
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    blurTitle(title: controller.bCar.value.featureCar[index].carTitle, context: context),
                                                    blurRating(rating: controller.bCar.value.featureCar[index].carRating, color: Colors.black, context: context),
                                                  ],
                                                ),
                                              ),
                                              Positioned(
                                                left: 20,
                                                right: 20,
                                                bottom: 10,
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(controller.bCar.value.featureCar[index].carNumber, style: const TextStyle(fontFamily: FontFamily.europaBold, color: Colors.white)),
                                                    Text('${controller.currencies['currency']}${controller.bCar.value.featureCar[index].carRentPrice}', style: const TextStyle(fontFamily: FontFamily.europaBold, color: Colors.white)),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          children: [
                                            carTool(image: 'assets/engine.png', title: '${controller.bCar.value.featureCar[index].engineHp} ${'hp'.tr}'),
                                            carTool(image: 'assets/manual-gearbox.png', title: controller.bCar.value.featureCar[index].carGear == '0' ? 'Automatic'.tr : 'Manual'.tr),
                                            carTool(image: 'assets/petrol.png', title: controller.bCar.value.featureCar[index].fuelType == '0' ? 'Petrol'.tr : controller.bCar.value.featureCar[index].fuelType == '1' ? 'Diesel'.tr : controller.bCar.value.featureCar[index].fuelType == '2' ? 'Electric'.tr : controller.bCar.value.featureCar[index].fuelType == '3' ? 'CNG'.tr : 'Petrol & CNG'.tr),
                                            carTool(image: 'assets/seat.png', title: '${controller.bCar.value.featureCar[index].totalSeat} ${'Seats'.tr}'),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            )
                          : ematyCar(title: 'Brand Car'.tr, colors: controller.textColor),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget carTool({required String image, required String title}) {
    return Row(
      children: [
        Image.asset(image, height: 20, width: 20, color: Get.find<BrandWiseController>().textColor),
        const SizedBox(width: 4),
        Text(title, style: TextStyle(fontFamily: FontFamily.europaWoff, color: Get.find<BrandWiseController>().textColor, fontSize: 13)),
      ],
    );
  }
}

class BrandWiseController extends GetxController {
  var isLoading = true.obs;
  var bCar = BrandModal(responseCode: '', result: '', responseMsg: '', featureCar: []).obs; // Initialize with an empty BrandModal
  var currencies = {}.obs;
  ColorNotifire notifire = ColorNotifire(); // Your color notifier class
  
  Color get bgColor =>  PaintColor.bgColor;
  Color get textColor =>   PaintColor.textColor;
  Color get cardColor =>  PaintColor.tranColor;

  BrandWiseController() {
    getvalidate();
  }

  Future<void> getvalidate() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    var id = jsonDecode(sharedPreferences.getString('UserLogin')!);
    var lat = jsonDecode(sharedPreferences.getString('lats') ?? '0.0');
    var long = jsonDecode(sharedPreferences.getString('longs') ?? '0.0');
    var dId = sharedPreferences.getString('lId');
    currencies.value = jsonDecode(sharedPreferences.getString('bannerData')!);
    await brandCar('$lat', '$long', '${id['id']}', dId ?? '');
  }

  Future<void> brandCar(String lats, String longs, String uid, String cityId) async {
    Map body = {
      "brand_id": uid,
      "lats": lats,
      "longs": longs,
      "uid": uid,
      "cityid": cityId,
    };
    try {
      var response = await http.post(Uri.parse(Config.baseUrl + Config.brandWise),
          body: jsonEncode(body),
          headers: {
            'Content-Type': 'application/json',
          });
      if (response.statusCode == 200) {
        bCar.value = brandModalFromJson(response.body);
        isLoading.value = false;
      }
    } catch (e) {}
  }
}
