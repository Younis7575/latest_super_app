// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:fuodz/Bike/controller/all_fav_controller.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';
// import 'package:get/get.dart'; 

// class AllFavoritesView extends StatelessWidget {
//   final AllFavoritesController controller = Get.put(AllFavoritesController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: PaintColor.bgColor,
//       appBar: AppBar(
//         backgroundColor: PaintColor.appBarColor,
//         title: Text('Favorite Bikes', style: TextStyle(color: PaintColor.textColor),)),
//       body: Obx(() {
//         if (controller.isLoading.value) {
//           return Center(child: CircularProgressIndicator(
//             backgroundColor: PaintColor.bgColor,
//           ));
//         }
//         if (controller.favorites.value.favorites == null || controller.favorites.value.favorites!.isEmpty) {
//           return Center(child: Text('No favorites found.'));
//         }
//         return ListView.builder(
//           itemCount: controller.favorites.value.favorites!.length,
//           itemBuilder: (context, index) {
//             final favorite = controller.favorites.value.favorites![index];
//             return ListTile(
//               title: Text(favorite.bike?.carName ?? 'Unknown Bike'),
//               subtitle: Text('Bike ID: ${favorite.bikeId}'),
//               trailing: Text('Added on: ${favorite.createdAt}'),
//             );
//           },
//         );
//       }),
//     );
//   }
// }


import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Bike/controller/all_fav_controller.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';

class AllFavoritesView extends StatelessWidget {
  final AllFavoritesController controller = Get.put(AllFavoritesController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text('Favorite Bikes', style: TextStyle(color: PaintColor.textColor)),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator(
            backgroundColor: PaintColor.bgColor,
          ));
        }
        if (controller.favorites.value.favorites == null || controller.favorites.value.favorites!.isEmpty) {
          return Center(child: Text('No favorites found.', style: TextStyle(color: PaintColor.textColor)));
        }

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,  
            childAspectRatio: 0.75,  
            crossAxisSpacing: 10, 
            mainAxisSpacing: 10,  
          ),
          padding: const EdgeInsets.all(10.0),  
          itemCount: controller.favorites.value.favorites!.length,
          itemBuilder: (context, index) {
            final favorite = controller.favorites.value.favorites![index];
            return CutCard(
              painter: SquareCard(),
              child: Card(
                color: PaintColor.tranColor,
                elevation: 4,  
              
                // shape: RoundedRectangleBorder(
                //   borderRadius: BorderRadius.circular(10),  
                // ),
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Image.network(
                          favorite.bike?.carPic ?? 'https://via.placeholder.com/150', 
                          fit: BoxFit.cover, // Cover to fill the space
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        favorite.bike?.carName ?? 'Unknown Bike',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: PaintColor.textColor,
                        ),
                      ),
                      Text('Bike ID: ${favorite.bikeId}', style: TextStyle(color: PaintColor.textColor)),
                      Text('Added on: ${favorite.createdAt}', style: TextStyle(color: PaintColor.textColor)),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
