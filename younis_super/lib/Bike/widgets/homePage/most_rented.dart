import 'package:fuodz/Bike/controller/available_bike_rent_controller.dart';
import 'package:fuodz/Bike/widgets/homePage/car.dart';
import 'package:fuodz/Bike/widgets/homePage/category.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Widget buildMostRented(Size size, ThemeData themeData) {
  
  final AvailableBikeListController availableBikeListController = Get.put(AvailableBikeListController());

  return Column(
    children: [
      buildCategory('Most Rented', size, themeData),
      Padding(
        padding: EdgeInsets.only(
          top: size.height * 0.015,
          left: size.width * 0.03,
          right: size.width * 0.03,
        ),
        child: Obx(() {

          if (availableBikeListController.isLoading.value) {
            return Center(
              child: CircularProgressIndicator(),
            );
          } else if (availableBikeListController.bikeList.isEmpty) {
            return Center(child: Text('No bikes available'));
          }

          return SizedBox(
            height: size.width * 0.55,
            width: availableBikeListController.bikeList.length * size.width * 0.5 * 1.03,
            child: ListView.builder(
              primary: false,
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: availableBikeListController.bikeList.length,
              itemBuilder: (context, index) {
                return buildCar(availableBikeListController.bikeList[index], size, themeData);
              },
            ),
          );
        }),
      ),
    ],
  );
}
