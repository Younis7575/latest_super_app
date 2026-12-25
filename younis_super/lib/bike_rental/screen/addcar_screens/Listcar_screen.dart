// ignore_for_file: file_names, prefer_typing_uninitialized_variables
import 'package:fuodz/bike_rental/rental_controller/bike_list_controller.dart';
import 'package:fuodz/bike_rental/screen/addcar_screens/addcar_screen.dart';
import 'package:fuodz/bike_rental/screen/addcar_screens/addcargallery_screen.dart';
import 'package:fuodz/bike_rental/utils/App_content.dart';
import 'package:fuodz/bike_rental/utils/Colors.dart';
import 'package:fuodz/bike_rental/utils/common_ematy.dart';
import 'package:fuodz/bike_rental/utils/common.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/fontfameli_model.dart';



class ListCarScreen extends StatelessWidget {
  final String? uid;
  const ListCarScreen({Key? key, this.uid}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ListCarController controller = Get.put(ListCarController());
    
    return Scaffold(
      backgroundColor: Colors.white, // Use appropriate color here
      appBar: AppBar(
        backgroundColor: onbordingBlue,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'My Car List'.tr,
          style: const TextStyle(
            fontFamily: FontFamily.europaBold,
            color: Colors.white,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Get.to(AddCarScreen(uid: uid == "0" ? "0" : uid));
              },
              child: Text(
                'Add Car'.tr,
                style: TextStyle(
                  fontFamily: FontFamily.europaBold,
                  color: onbordingBlue,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return loader(); // Loading widget
        } else if (controller.myCarListModal.isEmpty) {
          return ematyCar(title: 'My Car List'.tr, colors: Colors.black); // Empty widget
        } else {
          return SingleChildScrollView(
            child: Column(
              children: [
                ListTile(
                  leading: Text(
                    'List Of Car'.tr,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontFamily: FontFamily.europaBold,
                    ),
                  ),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.myCarListModal[0].mycarlist.length,
                  itemBuilder: (context, index) {
                    var car = controller.myCarListModal[0].mycarlist[index];
                    List<String> images = car.carImg.split("\$;");
                    return CarCard(
                      car: car,
                      images: images,
                      controller: controller,
                      index: index,
                      uid: uid,
                    );
                  },
                ),
              ],
            ),
          );
        }
      }),
    );
  }
}

class CarCard extends StatelessWidget {
  final car;
  final List<String> images;
  final ListCarController controller;
  final int index;
  final String? uid;

  CarCard({
    required this.car,
    required this.images,
    required this.controller,
    required this.index,
    required this.uid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      padding: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.grey.shade200,
      ),
      child: Column(
        children: [
          Stack(
            children: [
              CarouselSlider.builder(
                // carouselController: controller.carouselController,
                itemCount: images.length,
                itemBuilder: (context, index1, realIndex) {
                  return Image.network(
                    '${Config.imgUrl}${images[index1]}',
                    fit: BoxFit.cover,
                  );
                },
                options: CarouselOptions(
                  viewportFraction: 1,
                  onPageChanged: (index2, reason) {
                    controller.temp[index] = index2;
                  },
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                right: 10,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(car.carRating),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Get.to(AddCarGalleryScreen(
                              title: car.totalGallery == 0
                                  ? 'Add Gallery'
                                  : 'Edit Gallery',
                              uid: uid,
                              id: car.id,
                              carTitle: car.carTitle,
                            ));
                          },
                          child: Text(car.totalGallery == 0
                              ? 'Add Gallery'
                              : 'Edit Gallery'),
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.to(AddCarScreen(
                              uid: uid,
                              recordId: car.id,
                              title: car.carTitle,
                            ));
                          },
                          child: Text('Edit Car'.tr),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 10, right: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    carTool(
                      image: Appcontent.engine,
                      number: car.engineHp,
                      text: 'hp'.tr,
                    ),
                    carTool(
                      image: Appcontent.gearbox,
                      title: car.carGear == '1' ? 'Automatic'.tr : 'Manual'.tr,
                    ),
                    carTool(
                      image: Appcontent.petrol,
                      title: car.fuelType == '0'
                          ? 'Petrol'.tr
                          : car.fuelType == '1'
                              ? 'Diesel'.tr
                              : 'Electric'.tr,
                    ),
                    carTool(
                      image: Appcontent.seat,
                      number: car.totalSeat,
                      text: 'Seats'.tr,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget carTool({required String image, String? title, String? number, String? text}) {
    return Row(
      children: [
        Image.asset(image, height: 20, width: 20),
        SizedBox(width: 5),
        number != null
            ? Text('$number $text', style: TextStyle(color: Colors.black))
            : Text(title!, style: TextStyle(color: Colors.black)),
      ],
    );
  }
}
