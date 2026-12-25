import 'package:flutter/material.dart' show Colors;
import 'package:fuodz/Bike/model/bike_list_model.dart';
import 'package:fuodz/constants/api.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'dart:convert'; 
import 'package:fuodz/services/auth.service.dart';

class BikeListController extends GetxController {
  var isLoading = true.obs;
  var bikeList = <BikeListModel>[].obs;
  var userBikes = <BikeListModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchBikeList();
  }

  Future<void> fetchBikeList() async { 
   
      isLoading(true);
    try {
      var user = await AuthServices.getCurrentUser();  
      var userId = user.id;  
      var response = await http.get(Uri.parse('${Api.baseUrl}/cars_List'));
      print("Bike data : ${response.body}");
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
         print("Bike Status : ${response.statusCode}");
        bikeList.value = jsonResponse.map((data) => BikeListModel.fromJson(data)).toList();
      
        userBikes.value = bikeList.where((bike) => bike.ownerId == userId).toList();
        
      } else {
        Get.snackbar('Error', 'Failed to load data', colorText: Colors.white, backgroundColor: Colors.black87);
      }  
    } catch (e) {
      print(e);
      Get.snackbar('Error', 'Failed to load data', colorText: Colors.white, backgroundColor: Colors.black87);
    } finally {
      isLoading(false);
    }
  }
}
