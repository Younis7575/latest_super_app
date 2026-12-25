// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:fuodz/constants/api.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:fuodz/services/auth.service.dart';

// class FavoriteRemoveController extends GetxController {
//   var isLoading = false.obs;
 

//   Future<void> toggleFavorite(int bikeId) async {
//     isLoading(true);
//     var user = await AuthServices.getCurrentUser();
//     var userId = user.id;

//     final response = await http.post(
//       Uri.parse('${Api.baseUrl}/bike/favoriteOrRemove'),
//       headers: {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//       body: jsonEncode({
//         "user_id": userId.toString(),
//         "bike_id": bikeId.toString(),
//       }),
//     );

//     if (response.statusCode == 200) {
//       final jsonResponse = json.decode(response.body);
//       String message = jsonResponse['message'] ?? "Favorite status updated";
//       Get.snackbar("Success", message);
//     } else {
//       Get.snackbar("Error", "Failed to update favorite status");
//     }

//     isLoading(false);
//   }
// }


import 'package:fuodz/constants/api.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'dart:convert';
import 'package:fuodz/services/auth.service.dart';

class FavoriteRemoveController extends GetxController {
  var isLoading = false.obs;
  var favoriteList = <int>[].obs; 

  // Toggle favorite status for a bike
  Future<void> toggleFavorite(int bikeId) async {
    isLoading(true);
    var user = await AuthServices.getCurrentUser();
    var userId = user.id;

    final response = await http.post(
      Uri.parse('${Api.baseUrl}/bike/favoriteOrRemove'),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({
        "user_id": userId.toString(),
        "bike_id": bikeId.toString(),
      }),
    );

    if (response.statusCode == 200) {
      if (favoriteList.contains(bikeId)) {
        favoriteList.remove(bikeId); // Remove from favorites
      } else {
        favoriteList.add(bikeId); // Add to favorites
      }
      final jsonResponse = json.decode(response.body);
      String message = jsonResponse['message'] ?? "Favorite status updated";
      Get.snackbar("Success", message, colorText: Colors.white, backgroundColor: Colors.black87);
    } else {
      Get.snackbar("Error", "Failed to update favorite status", colorText: Colors.white, backgroundColor: Colors.black87);
    }

    isLoading(false);
  }

  // Check if a bike is a favorite
  bool isFavorite(int bikeId) {
    return favoriteList.contains(bikeId);
  }
}
