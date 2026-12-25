
import 'package:flutter/material.dart' show Colors;
import 'package:fuodz/constants/api.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
  import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/Bike/model/add_bike_model.dart'; // Ensure this import is correct

class AddBikeController extends GetxController {
  var isLoading = false.obs; 
var selectedImagePath = ''.obs;  


Future<void> pickImage() async {
  final ImagePicker picker = ImagePicker();
  final XFile? image = await picker.pickImage(source: ImageSource.gallery);

  if (image != null) {
    selectedImagePath.value = image.path; // Save the selected image path
  }
}

// Update the addBike method to include the image
Future<void> addBike(Map<String, dynamic> bikeData) async {
  isLoading(true); 
  var user = await AuthServices.getCurrentUser();
  var userId = user.id; 
  var username = user.id; 


  bikeData["car_owner_id"] = userId;
  bikeData["car_owner_username"] = username;

  if (selectedImagePath.value.isNotEmpty) {
    // You may want to convert the image to Base64 or use a multipart request
    // For now, we'll just log the image path
    bikeData["image_path"] = selectedImagePath.value;
  }

  final response = await http.post(
    Uri.parse('${Api.baseUrl}/rental/add-bike'),
    headers: {
      "Content-Type": "application/json",
      "Accept": "application/json",
    },
    body: jsonEncode(bikeData),
  );

  print("Add Rental Body: ${response.body}");

  if (response.statusCode == 200) {
    final jsonResponse = json.decode(response.body);
    AddBikeModel addBikeModel = AddBikeModel.fromJson(jsonResponse);
    Get.snackbar("Success", addBikeModel.message ?? "Bike added successfully", colorText: Colors.white, backgroundColor: Colors.black87);
  } else {
    Get.snackbar("Error", _reason(response.body), colorText: Colors.white, backgroundColor: Colors.black87);
  }
  isLoading(false);
}



}

String _reason(String body) {
  try {
    return json.decode(body)['message'].toString();
  } catch (_) {
    return "Failed to add bike";
  }
}
