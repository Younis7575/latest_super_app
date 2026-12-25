
 
import 'package:flutter/material.dart' show Colors;
import 'package:fuodz/Bike/model/bike_detail_model.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'dart:convert';

class BikeDetailController extends GetxController {
  var isLoading = true.obs;
  var bikeDetail = SingleBikeDetailModel().obs;
  var currentUserId;

  @override
  void onInit() {
    super.onInit();
    fetchCurrentUser();
  }

  // Fetch the current user's details
  Future<void> fetchCurrentUser() async {
    try {
      var user = await AuthServices.getCurrentUser();
      currentUserId = user.id;  
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch current user', colorText: Colors.white, backgroundColor: Colors.black87);
    }
  }
  

  // Method to fetch bike details by ID
  Future<void> fetchBikeDetail(int bikeId) async {
    isLoading(true);
    // try {
      final response = await http.get(
        Uri.parse('${Api.baseUrl}/single_bike_details_view/$bikeId'),
      );
      print("Bike Detail Response: ${response.body}");

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        print("Bike Detail Status: ${response.statusCode}");
        bikeDetail.value = SingleBikeDetailModel.fromJson(jsonData);
      } else {
        Get.snackbar('Error', 'Failed to load bike details', colorText: Colors.white, backgroundColor: Colors.black87);
      }
    // } catch (e) {
    //   Get.snackbar('Error', e.toString());
    // } finally {
      isLoading(false);
    // }
  }
}

