import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/bike_rental/controller/favorite_controller.dart';
import 'package:fuodz/bike_rental/model/favorite_modal.dart'; 
import 'package:fuodz/bike_rental/rental_controller/faovourite_rental_controller.dart';
import 'package:fuodz/bike_rental/utils/common.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:fuodz/bike_rental/utils/fontfameli_model.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:get/get.dart'; 

// class FavoriteScreen extends StatelessWidget {
//   final FavoriteRentalController favoriteController = Get.put(FavoriteRentalController());

//   @override
//   Widget build(BuildContext context) {
//     return Obx(() {
//       return Scaffold(
//         backgroundColor: PaintColor.bgColor,
//         appBar: AppBar(
//           backgroundColor: PaintColor.appBarColor,
//           title: Text(
//             'Favorites',
//             style: TextStyle(
//               color: PaintColor.textColor,
//             ),
//           ),
//           centerTitle: true,
//           actions: [
//             IconButton(
//               icon: Icon(favoriteController.isDarkMode.value ? Icons.light_mode : Icons.dark_mode),
//               onPressed: favoriteController.toggleDarkMode,
//             color: PaintColor.textColor,
//             ),
//           ],
//         ),
//         body: favoriteController.isLoading.value
//             ? Center(child: CircularProgressIndicator())
//             : favoriteController.favo.value?.featureCar == null || favoriteController.favo.value!.featureCar.isEmpty
//                 ? Center(
//                     child: Text(
//                       'No favorite cars yet!',
//                       style: TextStyle(
//                         color: favoriteController.isDarkMode.value ? Colors.white : Colors.black,
//                       ),
//                     ),
//                   )
//                 : ListView.builder(
//                     itemCount: favoriteController.favo.value?.featureCar.length ?? 0,
//                     itemBuilder: (context, index) {
//                       var car = favoriteController.favo.value!.featureCar[index];
//                       return Card(
//                         margin: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
//                         child: ListTile(
//                           title: Text(
//                             car.carTitle,
//                             style: TextStyle(
//                               color: favoriteController.isDarkMode.value ? Colors.white : Colors.black,
//                             ),
//                           ),
//                           subtitle: Text(
//                             car.carNumber,
//                             style: TextStyle(
//                               color: favoriteController.isDarkMode.value ? Colors.white70 : Colors.black54,
//                             ),
//                           ),
//                           trailing: IconButton(
//                             icon: Icon(Icons.delete, color: Colors.red),
//                             onPressed: () {
//                               favoriteController.removeFavorite(car.id);
//                             },
//                           ),
//                         ),
//                         color: favoriteController.isDarkMode.value ? Colors.grey[850] : Colors.white,
//                       );
//                     },
//                   ),
//       );
//     });
//   }
// }




import 'dart:convert'; 
import 'package:fluttertoast/fluttertoast.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http; 
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/App_content.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  FavoriteController favoriteController = Get.put(FavoriteController());
  // ColorNotifireController colorController = Get.put(ColorNotifireController());

  FavoriteModal? favo;
  bool loaders = true;

  Future favCar(uid, cityId) async {
    Map body = {
      "uid": uid,
      "lats": lat,
      "longs": long,
      "cityid": cityId,
    };
    print('Favorite $body');
    try {
      var response = await http.post(Uri.parse(Config.baseUrl + Config.uFavCar),
          body: jsonEncode(body),
          headers: {
            'Content-Type': 'application/json',
          });
      if (response.statusCode == 200) {
        setState(() {
          favo = favoriteModalFromJson(response.body);
          loaders = false;
        });
        var data = jsonDecode(response.body.toString());
        return data;
      }
    } catch (e) {}
  }

  Future favorite(uid, carId) async {
    Map body = {
      "uid": uid,
      "car_id": carId,
    };
    try {
      var response = await http.post(Uri.parse(Config.baseUrl + Config.uFav),
          body: jsonEncode(body),
          headers: {
            'Content-Type': 'application/json',
          });
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body.toString());
        return data;
      }
    } catch (e) {}
  }

  bool isLike = false;
  var userId;
  var carId;
  var cId;

  Future getValidate() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    userId = jsonDecode(sharedPreferences.getString('UserLogin')!);
    cId = jsonDecode(sharedPreferences.getString('lId').toString());
    favCar(userId['id'], cId);
  }

  var lat;
  var long;

  latMap() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    lat = preferences.getString('lats');
    long = preferences.getString('longs');
  }

  @override
  void initState() {
    latMap();
    getValidate();
    // colorController.getdarkmodepreviousstate();
    super.initState();
    favoriteController.changShimmer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        elevation: 0,
        centerTitle: true,
        title: 
        // Obx(
        //   () => 
          Text(
            "Favorites".tr,
            style: TextStyle(
              fontFamily: FontFamily.europaBold,
              fontSize: 15,
              color: PaintColor.textColor,
            ),
          ),
        // ),
      ),
      body: GetBuilder<FavoriteController>(builder: (favoriteController) {
        return loaders
            ? loader()
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Builder(
                      builder: (_) => Text(
                        "${favo?.featureCar.length} ${'cars'.tr}",
                        style: TextStyle(
                          fontFamily: FontFamily.europaBold,
                          fontSize: 15,
                          color: PaintColor.textColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: favo!.featureCar.isNotEmpty
                          ? ListView.builder(
                              itemCount: favo?.featureCar.length,
                              shrinkWrap: true,
                              itemBuilder: (context, index) {
                                return favoriteController.isLoading
                                    ? GestureDetector(
                                        onTap: () {
                                          Get.bottomSheet(
                                            isDismissible: false,
                                            backgroundColor:PaintColor.bgColor,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.vertical(
                                                top: Radius.circular(15),
                                              ),
                                            ),
                                            SingleChildScrollView(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(10),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Center(
                                                      child: Builder(
                                                        builder: (_) => Text(
                                                          'Remove From Favorites?'
                                                              .tr,
                                                          style: TextStyle(
                                                            color: PaintColor.textColor,
                                                            fontFamily:
                                                                FontFamily
                                                                    .europaBold,
                                                            fontSize: 18,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(vertical: 10),
                                                      child: Divider(
                                                        height: 10,
                                                        thickness: 1,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                    Row(
                                                      children: [
                                                        Container(
                                                          height: 80,
                                                          width: 100,
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(10),
                                                            image: DecorationImage(
                                                                image: NetworkImage(
                                                                    '${Config.imgUrl}${favo?.featureCar[index].carImg.toString().split("\$;").elementAt(0)}'),
                                                                fit:
                                                                    BoxFit.cover),
                                                          ),
                                                        ),
                                                        SizedBox(width: 10),
                                                        Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Builder(
                                                              builder: (_) => Text(
                                                                favo!.featureCar[
                                                                        index]
                                                                    .carTitle,
                                                                style: TextStyle(
                                                                  fontFamily:
                                                                      FontFamily
                                                                          .europaBold,
                                                                  color: PaintColor.textColor,
                                                                ),
                                                              ),
                                                            ),
                                                            SizedBox(height: 8),
                                                            Builder(
                                                              builder: (_) => Text(
                                                                favo!.featureCar[
                                                                        index]
                                                                    .carNumber,
                                                                style: TextStyle(
                                                                  fontFamily:
                                                                      FontFamily
                                                                          .europaBold,
                                                                  color:PaintColor.textColor,
                                                                ),
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              height: 30,
                                                              child: Row(
                                                                children: [
                                                                  Image.asset(
                                                                    Appcontent
                                                                        .star1,
                                                                    height: 16,
                                                                  ),
                                                                  SizedBox(
                                                                      width: 5),
                                                                  Builder(
                                                                    builder: (_) => Text(
                                                                      favo!
                                                                          .featureCar[
                                                                              index]
                                                                          .carRating,
                                                                      style: TextStyle(
                                                                          fontFamily: FontFamily
                                                                              .europaBold,
                                                                          color:PaintColor.textColor,),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 15),
                                                      child: Row(
                                                        children: [
                                                          Expanded(
                                                            child:
                                                                OutlinedButton(
                                                              style: OutlinedButton
                                                                  .styleFrom(
                                                                shape: RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(
                                                                                50)),
                                                                fixedSize: Size(
                                                                    Get.width,
                                                                    50),
                                                                // side: BorderSide(
                                                                //     color:
                                                                //         onbordingBlue),
                                                              ),
                                                              onPressed: () {
                                                                Get.back();
                                                              },
                                                              child: Text(
                                                                'Cancel'.tr,
                                                                style: TextStyle(
                                                                  color:PaintColor.textColor,
                                                                  fontFamily:
                                                                      FontFamily
                                                                          .europaBold,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          SizedBox(width: 10),
                                                          Expanded(
                                                            child: ElevatedButton(
                                                              style: ElevatedButton
                                                                  .styleFrom(
                                                                shape: RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(
                                                                                50)),
                                                                fixedSize: Size(
                                                                    Get.width,
                                                                    50),
                                                                backgroundColor:PaintColor.textColor,
                                                              ),
                                                              onPressed: () {
                                                                favorite(
                                                                  userId['id'],
                                                                  favo?.featureCar[
                                                                          index]
                                                                      .id,
                                                                ).then((value) {
                                                                  if (value[
                                                                          'ResponseCode'] ==
                                                                      '200') {
                                                                    favCar(
                                                                        userId[
                                                                            'id'],
                                                                        cId);
                                                                    setState(() {
                                                                      isLike =
                                                                          !isLike;
                                                                    });
                                                                    Get.back();
                                                                    Fluttertoast
                                                                        .showToast(
                                                                      msg: Safe.str(value[
                                                                          'ResponseMsg']),
                                                                    );
                                                                  }
                                                                });
                                                              },
                                                              child: Text(
                                                                'Remove'.tr,
                                                                style: TextStyle(
                                                                  color:
                                                                      Colors.white,
                                                                  fontFamily:
                                                                      FontFamily
                                                                          .europaBold,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                        child: favoriteController.changShimmer(),
                                      )
                                    : SizedBox();
                              },
                            )
                          : SizedBox()
                    ),
                  ],
                ),
              );
      }),
    );
  }
}
