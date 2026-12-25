// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:fuodz/Bike/controller/bike_rented_by_me_controller.dart';
// import 'package:fuodz/Bike/pages/bike_rented_by_me_detail_screen.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';
// import 'package:get/get.dart';

// class BikeRentalByMeScreen extends StatelessWidget {
//   final BikeRentalByMeController controller = Get.put(BikeRentalByMeController());

//   @override
//   Widget build(BuildContext context) {
//     controller.fetchRentedBikes();

//     return Scaffold(
//       backgroundColor: PaintColor.bgColor,
//       appBar: AppBar(
//         backgroundColor: PaintColor.appBarColor,
//         title: Text(
//           'My Rented Bikes',
//           style: TextStyle(color: PaintColor.textColor),
//         ),
//       ),
//       body: Obx(
//         () {
//           if (controller.isLoading.value) {
//             return Center(child: CircularProgressIndicator());
//           } else if (controller.rentedBikes.isEmpty) {
//             return Center(
//               child: Text(
//                 "You don't have any rented bikes",
//                 style: TextStyle(fontSize: 18, color: PaintColor.textColor),
//               ),
//             );
//           } else {
//             return ListView.builder(
//               itemCount: controller.rentedBikes.length,
//               itemBuilder: (context, index) {
//                 final bike = controller.rentedBikes[index];
//                 return ListTile(
//                   leading: Image.network(bike.bike?.carPic ?? ''),
//                   title: Text(bike.bike?.carName ?? 'Unknown Bike',style: TextStyle(color: PaintColor.textColor),),
//                   subtitle: Text('Rent Price: ${bike.bike?.rentPrice ?? 'N/A'}',style: TextStyle(color: PaintColor.textColor),),
//                   onTap: () {
//                     Get.to(() => BikeRentalByMeDetailScreen(bike: bike));
//                   },
//                 );
//               },
//             );
//           }
//         },
//       ),
//     );
//   }
// }


import 'package:fuodz/Bike/controller/bike_rented_by_me_controller.dart';
import 'package:fuodz/Bike/pages/bike_rented_by_me_detail_screen.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';

class BikeRentalByMeScreen extends StatelessWidget {
  final BikeRentalByMeController controller =
      Get.put(BikeRentalByMeController());

  @override
  Widget build(BuildContext context) {
    controller.fetchRentedBikes();

    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'My Rented Bikes',
          style: TextStyle(color: PaintColor.textColor),
        ),
      ),
      body: Obx(
        () {
          if (controller.isLoading.value) {
            return Center(child: CircularProgressIndicator());
          } else if (controller.rentedBikes.isEmpty) {
            return Center(
              child: Text(
                "You don't have any rented bikes",
                style: TextStyle(fontSize: 18, color: PaintColor.textColor),
              ),
            );
          } else {
            return GridView.builder(
              padding: const EdgeInsets.all(8.0),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // Number of columns in the grid
                crossAxisSpacing: 8.0,
                mainAxisSpacing: 8.0,
                childAspectRatio: 0.75, // Aspect ratio of each grid item
              ),
              itemCount: controller.rentedBikes.length,
              itemBuilder: (context, index) {
                final bike = controller.rentedBikes[index];
                return GestureDetector(
                  onTap: () {
                    Get.to(() => BikeRentalByMeDetailScreen(bike: bike));
                  },
                  child: CutCard(
                    painter: SquareCard(),
                    child: Container(
                      // decoration: BoxDecoration(
                      //   color: Colors.white,
                      //   borderRadius: BorderRadius.circular(12),
                      //   boxShadow: [
                      //     BoxShadow(
                      //       color: Colors.black12,
                      //       blurRadius: 4,
                      //       spreadRadius: 2,
                      //     ),
                      //   ],
                      // ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // ClipRRect(
                          //   borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                          //   child: Image.network(
                          //     bike.bike?.carPic ?? '',
                          //     fit: BoxFit.cover,
                          //     height: 120,
                          //     width: double.infinity,
                          //   ),
                          // ),
                          ClipRRect(
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(12)),
                            child: Image.network(
                              bike.bike?.carPic ?? '',
                              // fit: BoxFit.cover,
                              height: 40, 
                              width: 40,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset(
                                  'assets/images/placeholder2.png',
                                  height: 80, 
                              width: 80,
                                  // width: double.infinity,
                                );
                              },
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bike.bike?.carName ?? 'Unknown Bike',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: PaintColor.textColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Rent Price: ${bike.bike?.rentPrice ?? 'N/A'}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: PaintColor.textColor,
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
            );
          }
        },
      ),
    );
  }
}
