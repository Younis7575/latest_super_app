
import 'package:flutter/material.dart' show Colors;
import 'package:fuodz/Bike/model/bike_rented_by_me_model.dart';
import 'package:fuodz/constants/api.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'dart:convert'; 
import 'package:fuodz/services/auth.service.dart';

class BikeRentalByMeController extends GetxController {
  var rentedBikes = <RentedBikes>[].obs;
  var isLoading = false.obs;

  Future<void> fetchRentedBikes() async {
    isLoading(true);
    try {
    // try {
      var user = await AuthServices.getCurrentUser();
      var userId = user.id;

      final response = await http.get(
        // Uri.parse("https://glover.edentech.online/api/bike/rentedbyme/$userId"),
        Uri.parse('${Api.baseUrl}/bike/rentedbyme/$userId'),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },                                      
      );
      print(userId);
      print("Rent by me Api ${response.body}");

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        BikeRentedByMeModel bikeRentedByMeModel = BikeRentedByMeModel.fromJson(data);
        rentedBikes.value = bikeRentedByMeModel.rentedBikes ?? [];
      } else {
        Get.snackbar("Error", "Failed to fetch rented bikes data", colorText: Colors.white, backgroundColor: Colors.black87);
      }
    } catch (e) {
      print(e);
      Get.snackbar('Error', 'Failed to fetch rented bikes data', colorText: Colors.white, backgroundColor: Colors.black87);
    } finally {
      isLoading(false);
    }
    // }
  }
}
