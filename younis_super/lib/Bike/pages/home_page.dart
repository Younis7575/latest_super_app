// import 'package:fuodz/Bike/controller/bike_list_controller.dart';
// import 'package:fuodz/Bike/pages/all_fav_remove_screen.dart';
// import 'package:fuodz/Bike/widgets/homePage/most_rented.dart';
// import 'package:fuodz/Bike/widgets/homePage/top_brands.dart';
// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
// import 'package:fuodz/constants/ui_data/home_card.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';
// import 'package:get/get.dart'; 
// import 'package:google_fonts/google_fonts.dart';
// import 'package:unicons/unicons.dart';

// class BileListHomeScreen extends StatelessWidget { 

//   final BikeListController bikeListController = Get.put(BikeListController());

//   @override
//   Widget build(BuildContext context) {



//     Size size = MediaQuery.of(context).size;  
//     ThemeData themeData = Theme.of(context);
//     return Scaffold(
//       backgroundColor: PaintColor.bgColor,
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         actions: [
//           IconButton(onPressed: (){
//             Get.to(()=>AllFavoritesView());
//           }, icon: Icon(Icons.favorite_border))
//         ],
//         backgroundColor: PaintColor.appBarColor,
//         title: Text("Bike List",style: TextStyle(color: PaintColor.textColor),),
//       ) ,
//       body: SafeArea(
//         child: ListView(
//           children: [
//             Padding(
//               padding: EdgeInsets.only(
//                 top: size.height * 0.04,
//                 left: size.width * 0.05,
//                 right: size.width * 0.05,
//               ),
//               child: Column(
//                 children: [   
//                   Row(
//                   children: [
//                     SizedBox(
//                       width: size.width * 0.65,
//                       height: size.height * 0.06,
//                       child: CustomPaint(
//                         painter: CustomSuperForm(),
//                         child: TextField(
//                           //searchbar
//                           style: GoogleFonts.poppins(
//                             color: themeData.primaryColor,
//                           ),
//                           textInputAction: TextInputAction.next,
//                           decoration: InputDecoration(
//                             contentPadding: EdgeInsets.only(
//                               top: size.height * 0.01,
//                               left: size.width * 0.04,
//                               right: size.width * 0.04,
//                             ), 
//                             border:InputBorder.none,
//                             hintStyle: GoogleFonts.poppins(
//                               color: themeData.primaryColor,
//                             ),
//                             hintText: 'Search a bike',
//                           ),
//                         ),
//                       ),
//                     ),
//                     Padding(
//                       padding: EdgeInsets.only(
//                         left: size.width * 0.025,
//                       ),
//                       child: Container(
//                         height: size.height * 0.06,
//                         width: size.width * 0.14,
                       
//                         child: CustomPaint(
//                           painter: HomeCard(),
//                           child: Icon(
//                             Icons.search,
//                             color: Colors.white,
//                             size: size.height * 0.032,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 ],
//               ),
//             ),
//             buildTopBrands(size, themeData),
//             buildMostRented(size, themeData),
//           ],
//         ),
//       ),
//     );
//   }

//   OutlineInputBorder textFieldBorder() {
//     return OutlineInputBorder(
//       borderRadius: const BorderRadius.all(Radius.circular(15.0)),
//       borderSide: BorderSide(
//         color: Colors.grey.withOpacity(0.5),
//         width: 1.0,
//       ),
//     );
//   }
// }

import 'package:fuodz/Bike/controller/bike_list_controller.dart';
import 'package:fuodz/Bike/controller/bike_search_controller.dart'; // Import the search controller
import 'package:fuodz/Bike/pages/all_fav_remove_screen.dart';
import 'package:fuodz/Bike/widgets/homePage/most_rented.dart';
import 'package:fuodz/Bike/widgets/homePage/top_brands.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart'; 
import 'package:google_fonts/google_fonts.dart';

class BileListHomeScreen extends StatelessWidget { 

  final BikeListController bikeListController = Get.put(BikeListController());
  final BikeSearchController bikeSearchController = Get.put(BikeSearchController()); // Initialize search controller

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;  
    ThemeData themeData = Theme.of(context);
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(onPressed: () {
            Get.to(() => AllFavoritesView());
          }, icon: Icon(Icons.favorite_border))
        ],
        backgroundColor: PaintColor.appBarColor,
        title: Text("Bike List", style: TextStyle(color: PaintColor.textColor)),
      ),
      body: SafeArea(
        child: ListView(
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: size.height * 0.04,
                left: size.width * 0.05,
                right: size.width * 0.05,
              ),
              child: Column(
                children: [   
                  Row(
                    children: [
                      SizedBox(
                        width: size.width * 0.65,
                        height: size.height * 0.06,
                        child: CustomPaint(
                          painter: CustomSuperForm(),
                          child: TextField(
                            onChanged: (value) {
                              if (value.isNotEmpty) {
                                bikeSearchController.searchBikes(value);  
                              }
                            },
                            style: GoogleFonts.poppins(
                              color: themeData.primaryColor,
                            ),
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.only(
                                top: size.height * 0.01,
                                left: size.width * 0.04,
                                right: size.width * 0.04,
                              ), 
                              border: InputBorder.none,
                              hintStyle: GoogleFonts.poppins(
                                color: themeData.primaryColor,
                              ),
                              hintText: 'Search a bike',
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: size.width * 0.025),
                        child: GestureDetector(
                          onTap: () {
                           
                           
                          },
                          child: Container(
                            height: size.height * 0.06,
                            width: size.width * 0.14,
                            child: CutCard(
                              painter: HomeCard(),
                              child: Icon(
                                Icons.search,
                                color: Colors.white,
                                size: size.height * 0.032,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.02), // Add some space
                  Obx(() {
                    // Display loading indicator while searching
                    if (bikeSearchController.isLoading.value) {
                      return CircularProgressIndicator();
                    } else if (bikeSearchController.bikeSearchModel.value.message != null) {
                      return Text(bikeSearchController.bikeSearchModel.value.message!); // Display error message if any
                    } else {
                      // Display search results
                      final bikes = bikeSearchController.bikeSearchModel.value.data ?? [];
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: bikes.length,
                        itemBuilder: (context, index) {
                          final bike = bikes[index];
                          return ListTile(
                            title: Text(bike.carName ?? 'Unknown Bike'),
                            subtitle: Text(bike.carDetails ?? 'No Details Available'),
                          );
                        },
                      );
                    }
                  }),
                ],
              ),
            ),
            buildTopBrands(size, themeData),
            buildMostRented(size, themeData),
          ],
        ),
      ),
    );
  }

  OutlineInputBorder textFieldBorder() {
    return OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(15.0)),
      borderSide: BorderSide(
        color: Colors.grey.withOpacity(0.5),
        width: 1.0,
      ),
    );
  }
}
