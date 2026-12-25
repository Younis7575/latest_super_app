// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart'; 
// import 'package:fuodz/Bike/model/bike_rented_by_me_model.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';


// class BikeRentalByMeDetailScreen extends StatelessWidget {
//   final RentedBikes bike;

//   BikeRentalByMeDetailScreen({required this.bike});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         backgroundColor: PaintColor.bgColor,
//       appBar: AppBar(
//         backgroundColor: PaintColor.appBarColor,
//         title: Text(bike.bike?.carName ?? "Bike Details",
//           style: TextStyle(color: PaintColor.textColor),
//         ),
//       ),
//       // appBar: AppBar(title: Text(bike.bike?.carName ?? "Bike Details")),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Image.network(bike.bike?.carPic ?? '', height: 200, fit: BoxFit.cover),
//               ClipRRect(
//                             borderRadius:
//                                 BorderRadius.vertical(top: Radius.circular(12)),
//                             child: Image.network(
//                               bike.bike?.carPic ?? '',
//                               // fit: BoxFit.cover,
//                               height: 40, 
//                               width: 40,
//                               errorBuilder: (context, error, stackTrace) {
//                                 return Image.asset(
//                                   'assets/images/placeholder2.png',
//                                   height: 80, 
//                               width: 80,
//                                   // width: double.infinity,
//                                 );
//                               },
//                             ),
//                           ),
//             SizedBox(height: 16),
//             Text('Bike Name: ${bike.bike?.carName ?? 'N/A'}', style: TextStyle(fontSize: 18)),
//             Text('Model: ${bike.bike?.carModel ?? 'N/A'}', style: TextStyle(fontSize: 16)),
//             Text('Type: ${bike.bike?.carType ?? 'N/A'}', style: TextStyle(fontSize: 16)),
//             Text('Sit Number: ${bike.bike?.sitNumber ?? 'N/A'}', style: TextStyle(fontSize: 16)),
//             Text('Color: ${bike.bike?.carColor ?? 'N/A'}', style: TextStyle(fontSize: 16)),
//             Text('Rent Price: ${bike.bike?.rentPrice ?? 'N/A'}', style: TextStyle(fontSize: 16)),
//             Text('Start Date: ${bike.rentalStartDate ?? 'N/A'}', style: TextStyle(fontSize: 16)),
//             Text('End Date: ${bike.rentalEndDate ?? 'N/A'}', style: TextStyle(fontSize: 16)),
//             Text('Owner Name: ${bike.bike?.carOwnerName ?? 'N/A'}', style: TextStyle(fontSize: 16)),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'dart:math';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:get/get.dart';
import 'package:unicons/unicons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/Bike/model/bike_rented_by_me_model.dart';

class BikeRentalByMeDetailScreen extends StatelessWidget {
  final RentedBikes bike;

  BikeRentalByMeDetailScreen({required this.bike});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          bike.bike?.carName ?? "Bike Details",
          style: TextStyle(color: PaintColor.textColor),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Display bike image or a placeholder if not available
            // bike.bike?.carPic != null
            //     ? Image.network(
            //         bike.bike?.carPic ?? "",
            //         height: size.width * 0.5,
            //         width: double.infinity,
            //         fit: BoxFit.cover,
            //       )
            //     : Icon(Icons.motorcycle, size: size.width * 0.5),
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
                                  height: size.width * 0.5,
                              width: double.infinity,
                                  // width: double.infinity,
                                );
                              },
                            ),
                          ),
            SizedBox(height: 16),
            Row(
              children: [
                Text(
                  bike.bike?.carName ?? "No Name",
                  style: GoogleFonts.poppins(
                    fontSize: size.width * 0.06,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  "\$${bike.bike?.rentPrice ?? 0}",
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildStat(UniconsLine.dashboard, "Model", bike.bike?.carModel ?? 'N/A', size),
                buildStat(UniconsLine.users_alt, "Seats", bike.bike?.sitNumber?.toString() ?? 'N/A', size),
                buildStat(UniconsLine.palette, "Color", bike.bike?.carColor ?? 'N/A', size),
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
              bike.bike?.carDetails ?? "No details available.",
              style: GoogleFonts.poppins(fontSize: size.width * 0.04),
            ),
            SizedBox(height: 16),
            Text(
              "Rental Information:",
              style: GoogleFonts.poppins(
                fontSize: size.width * 0.05,
                fontWeight: FontWeight.bold,
              ),
            ),
            buildAdditionalInfo("Start Date", bike.rentalStartDate ?? 'N/A'),
            buildAdditionalInfo("End Date", bike.rentalEndDate ?? 'N/A'),
            buildAdditionalInfo("Owner", bike.bike?.carOwnerName ?? 'N/A'),
          ],
        ),
      ),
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
                Text(
                  desc,
                  style: GoogleFonts.poppins(
                    color: PaintColor.textColor,
                    fontSize: size.width * 0.04,
                    fontWeight: FontWeight.bold,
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
          Text(
            info,
            style: GoogleFonts.poppins(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
