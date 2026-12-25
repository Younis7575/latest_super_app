
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/bike_rental/screen/detailcar/buycardetails_screen.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Bike/controller/fav_remove_controller.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/Bike/pages/bike_rental_screen.dart';
import 'package:get/get.dart';
import 'package:unicons/unicons.dart';
import '../controller/bike_detail_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:unicons/unicons.dart';

class BikeDetailView extends StatelessWidget {
  final int bikeId;
  final BikeDetailController controller = Get.put(BikeDetailController());
  final FavoriteRemoveController favoriteController = Get.put(FavoriteRemoveController());

  BikeDetailView({required this.bikeId});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    controller.fetchBikeDetail(bikeId);

    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => BikeRentalScreen(bikeId: bikeId));
        },
        child: const Icon(Icons.shopping_cart_outlined),
      ),
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          "Bike Details",
          style: TextStyle(color: PaintColor.textColor),
        ),
        actions: [
          Obx(() {
            return IconButton(
              icon: Icon(
                favoriteController.isFavorite(bikeId)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: favoriteController.isFavorite(bikeId) ? Colors.red : null,
              ),
              onPressed: () {
                favoriteController.toggleFavorite(bikeId);
              },
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        } else {
          final bike = controller.bikeDetail.value;
          return SingleChildScrollView(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bike.carPic != null
                    ? Image.network(
                        bike.carPic ?? "",
                        height: size.width * 0.5,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Icon(Icons.motorcycle, size: size.width * 0.5),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        bike.carName ?? "No Name",
                        style: GoogleFonts.poppins(
                          fontSize: size.width * 0.06,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      "\$${bike.rentPrice ?? 0}",
                      style: GoogleFonts.poppins(
                        fontSize: size.width * 0.05,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "/per day",
                      style: GoogleFonts.poppins(
                        fontSize: size.width * 0.03,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Wrap(
                  spacing: size.width * 0.05,
                  runSpacing: 8.0,
                  children: [
                    buildStat(UniconsLine.dashboard, "Model", bike.carModel ?? 'N/A', size),
                    buildStat(UniconsLine.users_alt, "Seats", bike.sitNumber?.toString() ?? 'N/A', size),
                    buildStat(UniconsLine.palette, "Color", bike.carColor ?? 'N/A', size),
                  ],
                ),
                SizedBox(height: 16),
                Text(
                  "Details:",
                  style: GoogleFonts.poppins(
                    fontSize: size.width * 0.05,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  bike.carDetails ?? "No details available.",
                  style: GoogleFonts.poppins(fontSize: size.width * 0.04),
                ),
                SizedBox(height: 16),
                Text(
                  "Additional Information:",
                  style: GoogleFonts.poppins(
                    fontSize: size.width * 0.05,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                buildAdditionalInfo("Type", bike.carType ?? 'N/A'),
                buildAdditionalInfo("Buy Date", bike.carBuyDate ?? 'N/A'),
                buildAdditionalInfo("Owner", bike.carOwnerName ?? 'N/A'),
                SizedBox(height: 20),
              ],
            ),
          );
        }
      }),
    );
  }

  Padding buildStat(IconData icon, String title, String desc, Size size) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.015),
      child: SizedBox(
        height: size.width * 0.32,
        width: size.width * 0.25,
        child: CutCard(
          painter: SquareCard(),
          child: Padding(
            padding: EdgeInsets.only(top: size.width * 0.03, left: size.width * 0.03),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  color: PaintColor.iconColor2,
                  size: size.width * 0.08,
                ),
                Padding(
                  padding: EdgeInsets.only(top: size.width * 0.02),
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: PaintColor.textColor,
                      fontSize: size.width * 0.05,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Flexible(
                  child: Text(
                    desc,
                    style: GoogleFonts.poppins(
                      color: PaintColor.textColor,
                      fontSize: size.width * 0.04,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildAdditionalInfo(String title, String info) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        children: [
          Text(
            "$title: ",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              info,
              style: GoogleFonts.poppins(fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}


// class BikeDetailView extends StatelessWidget {
//   final int bikeId;
//   final BikeDetailController controller = Get.put(BikeDetailController());
//   final FavoriteRemoveController favoriteController = Get.put(FavoriteRemoveController());

//   BikeDetailView({required this.bikeId});

//   @override
//   Widget build(BuildContext context) {
//     Size size = MediaQuery.of(context).size;
 
//     controller.fetchBikeDetail(bikeId);

//     return Scaffold(
//       backgroundColor: PaintColor.bgColor,
//       floatingActionButton: FloatingActionButton(onPressed: (){
//         // BuyCarDetailsScreen
//         Get.to(BuyCarDetailsScreen(CarId: "2", price: '10000', withDriver: 'apsp', ptype: '', minHrs: ""));
//       }),
//       appBar: AppBar(
//         backgroundColor: PaintColor.appBarColor,
//         title: Text("Bike Details",style: TextStyle(color: PaintColor.textColor),),
//           actions: [
//           Obx(() {
//             return IconButton(
//               icon: Icon(
//                 favoriteController.isFavorite(bikeId)
//                     ? Icons.favorite
//                     : Icons.favorite_border,
//                 color: favoriteController.isFavorite(bikeId) ? Colors.red : null,
//               ),
//               onPressed: () {
//                 favoriteController.toggleFavorite(bikeId);
//               },
//             );
//           }),
//         ],
//       ),
//       body: Obx(() {
//         if (controller.isLoading.value) {
//           return Center(child: CircularProgressIndicator());
//         } else {
//           final bike = controller.bikeDetail.value;
//           return SingleChildScrollView(
//             padding: EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [

//                 bike.carPic != null
//                     ? Image.network(
//                         bike.carPic ?? "",
//                         height: size.width * 0.5,
//                         width: double.infinity,
//                         fit: BoxFit.cover,
//                       )
//                     : Icon(Icons.motorcycle, size: size.width * 0.5),
//                 SizedBox(height: 16),
//                 Row(
//                   children: [
//                     Text(
//                       bike.carName ?? "No Name",
//                       style: GoogleFonts.poppins(
//                         fontSize: size.width * 0.06,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const Spacer(),
//                     Text(
//                       "\$${bike.rentPrice ?? 0}",
//                       style: GoogleFonts.poppins(
//                         fontSize: size.width * 0.05,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     Text(
//                       "/per day",
//                       style: GoogleFonts.poppins(
//                         fontSize: size.width * 0.03,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 8),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     buildStat(UniconsLine.dashboard, "Model", bike.carModel ?? 'N/A', size),
//                     buildStat(UniconsLine.users_alt, "Seats", bike.sitNumber?.toString() ?? 'N/A', size),
//                     buildStat(UniconsLine.palette, "Color", bike.carColor ?? 'N/A', size),
//                   ],
//                 ),
//                 SizedBox(height: 16),
//                 Text(
//                   "Details:",
//                   style: GoogleFonts.poppins(
//                     fontSize: size.width * 0.05,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   bike.carDetails ?? "No details available.",
//                   style: GoogleFonts.poppins(fontSize: size.width * 0.04),
//                 ),
//                 SizedBox(height: 16),
//                 Text(
//                   "Additional Information:",
//                   style: GoogleFonts.poppins(
//                     fontSize: size.width * 0.05,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),

//                 buildAdditionalInfo("Type", bike.carType ?? 'N/A'),
//                 buildAdditionalInfo("Buy Date", bike.carBuyDate ?? 'N/A'),
//                 buildAdditionalInfo("Owner", bike.carOwnerName ?? 'N/A'),
                
//                 SizedBox(height: 20),
//               ],
//             ),
//           );
//         }
//       }),
//     );
//   }

//   Padding buildStat(IconData icon, String title, String desc, Size size) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: size.width * 0.015),
//       child: SizedBox(
//         height: size.width * 0.32,
//         width: size.width * 0.25,
//         child: CustomPaint(
//           painter: SquareCard(),
//           child: Padding(
//             padding: EdgeInsets.only(top: size.width * 0.03, left: size.width * 0.03),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Icon(
//                   icon,
//                   color: PaintColor.iconColor2,
//                   size: size.width * 0.08,
//                 ),
//                 Padding(
//                   padding: EdgeInsets.only(top: size.width * 0.02),
//                   child: Text(
//                     title,
//                     style: GoogleFonts.poppins(
//                       color: PaintColor.textColor,
//                       fontSize: size.width * 0.05,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//                 Text(
//                   desc,
//                   style: GoogleFonts.poppins(
//                     color: PaintColor.textColor,
//                     fontSize: size.width * 0.04,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget buildAdditionalInfo(String title, String info) {
//     return Padding(
//       padding: const EdgeInsets.only(top: 8.0),
//       child: Row(
//         children: [
//           Text(
//             "$title: ",
//             style: GoogleFonts.poppins(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           Text(
//             info,
//             style: GoogleFonts.poppins(fontSize: 16),
//           ),
//         ],
//       ),
//     );
//   }

//   Align buildSelectButton(Size size) {
//     return Align(
//       alignment: Alignment.bottomCenter,
//       child: Padding(
//         padding: EdgeInsets.only(bottom: size.height * 0.01),
//         child: SizedBox(
//           height: size.height * 0.07,
//           width: size.width,
//           child: InkWell(
//             onTap: () {
//             },
//             child: Container(
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(15),
//                 color: const Color(0xff3b22a1),
//               ),
//               child: Align(
//                 child: Text(
//                   'Select',
//                   textAlign: TextAlign.center,
//                   style: GoogleFonts.lato(
//                     fontSize: size.height * 0.02,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
