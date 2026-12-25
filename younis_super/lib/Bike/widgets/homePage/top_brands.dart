// import 'package:fuodz/Bike/controller/bike_list_controller.dart';
// import 'package:fuodz/Bike/pages/bike_detail_view.dart';
// import 'package:fuodz/Bike/widgets/homePage/brand_logo.dart';
// import 'package:fuodz/Bike/widgets/homePage/category.dart';
// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// Column buildTopBrands(Size size, ThemeData themeData) {
//   final BikeListController bikeListController = Get.put(BikeListController());

//   return Column(
//     children: [
//       buildCategory('Top Brands', size, themeData),
//       Padding(
//         padding: EdgeInsets.only(top: size.height * 0.015),
//         child: Obx(() {
//           if (bikeListController.isLoading.value) {
//             return Center(child: CircularProgressIndicator());
//           } else if (bikeListController.bikeList.isEmpty) {
//             return Center(child: Text('No cars available.'));
//           } else {
//             return Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: bikeListController.bikeList.take(4).map((bike) {
//                 return GestureDetector(
//                   onTap: () {
//                     Get.to(() => BikeDetailView(bikeId: bike.id!));
//                   },
//                   child: buildBrandLogo(
//                     Image.network(
//                       bike.carPic ?? '',
//                       height: size.width * 0.1,
//                       width: size.width * 0.15,
//                       fit: BoxFit.fill,
//                       errorBuilder: (context, error, stackTrace) {
//                         return Icon(
//                           Icons.car_rental,
//                           size: size.width * 0.1,
//                         );
//                       },
//                     ),
//                     size,
//                   ),
//                 );
//               }).toList(),
//             );
//           }
//         }),
//       ),
//     ],
//   );
// }


import 'package:fuodz/Bike/controller/bike_list_controller.dart';
import 'package:fuodz/Bike/pages/bike_detail_view.dart';
import 'package:fuodz/Bike/widgets/homePage/brand_logo.dart';
import 'package:fuodz/Bike/widgets/homePage/category.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Column buildTopBrands(Size size, ThemeData themeData) {
  final BikeListController bikeListController = Get.put(BikeListController());

  return Column(
    children: [
      buildCategory('Top Brands', size, themeData),
      Padding(
        padding: EdgeInsets.only(top: size.height * 0.015),
        child: Obx(() {
          if (bikeListController.isLoading.value) {
            return Center(child: CircularProgressIndicator());
          } else if (bikeListController.bikeList.isEmpty) {
            return Center(child: Text('No cars available.'));
          } else {
            return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: bikeListController.bikeList.take(4).map((bike) {
                  return GestureDetector(
                    onTap: () {
                      Get.to(() => BikeDetailView(bikeId: bike.id!));
                    },
                    child: buildBrandLogo(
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
                    ),
                  );
                }).toList(),
              ),
            );
          }
        }),
      ),
    ],
  );
}
