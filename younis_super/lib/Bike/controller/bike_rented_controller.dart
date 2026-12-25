
import 'package:flutter/material.dart' show Colors;
import 'package:fuodz/constants/api.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'dart:convert';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/Bike/model/bike_rented_model.dart';
 

class BikeRentalController extends GetxController {
  var isLoading = false.obs;

Future<void> rentBike(Map<String, dynamic> rentalData) async {
    isLoading(true); 
    var user = await AuthServices.getCurrentUser();
    var userId = user.id; 
    var username = user.id;  
    
    rentalData["user_id"] = userId.toString(); 
    rentalData["user_name"] = username.toString();

    final response = await http.post(
        Uri.parse('${Api.baseUrl}/bike/rent'),
        headers: {
            "Content-Type": "application/json",
            "Accept": "application/json",
        },
        body: jsonEncode(rentalData),
    );

    print("Add Rental Body: ${response.body}");

    if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        BikeRentedModel rentBikeModel = BikeRentedModel.fromJson(jsonResponse);
        Get.snackbar("Success", rentBikeModel.message ?? "Bike Rented successfully", colorText: Colors.white, backgroundColor: Colors.black87);
    } else {
        Get.snackbar("Error", _reason(response.body), colorText: Colors.white, backgroundColor: Colors.black87);
    }
    isLoading(false);
}

}

/// What the server says is wrong, such as a bike number that does not exist.
String _reason(String body) {
  try {
    return json.decode(body)['message'].toString();
  } catch (_) {
    return "The bike could not be rented";
  }
}
