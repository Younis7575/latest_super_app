import 'package:fuodz/Bike/controller/available_bike_rent_controller.dart';
import 'package:fuodz/Bike/controller/bike_list_controller.dart';
import 'package:fuodz/Bike/widgets/homePage/brand_logo.dart'; 
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';

class ListViewMostRentedScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AvailableBikeListController bikeListController = Get.put(AvailableBikeListController());
    final Size size = MediaQuery.of(context).size; 

    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text("Most Rented",style: TextStyle(color: PaintColor.textColor),),
      ) , 
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [ 
            SizedBox(height: size.height * 0.015),
            Expanded(
              child: Obx(() {
                if (bikeListController.isLoading.value) {
                  return Center(child: CircularProgressIndicator());
                } else if (bikeListController.bikeList.isEmpty) {
                  return Center(child: Text('No cars available.'));
                } else {
                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, 
                      crossAxisSpacing: 16.0,
                      mainAxisSpacing: 16.0,
                      childAspectRatio: 3 / 2,
                    ),
                    itemCount: bikeListController.bikeList.length,
                    itemBuilder: (context, index) {
                      var bike = bikeListController.bikeList[index];
                      return 
                     buildBrandLogo(
                      Image.network(
                        bike.carPic ?? '',
                        height: size.width * 0.1,
                        width: size.width * 0.15,
                        fit: BoxFit.fill,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.car_rental,
                            size: size.width * 0.1,
                          );
                        },
                      ),
                      size,
                      bike.carName ?? 'Unknown',  
                    );
                    },
                  );
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}
