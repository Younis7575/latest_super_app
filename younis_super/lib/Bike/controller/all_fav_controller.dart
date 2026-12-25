import 'package:flutter/material.dart' show Colors;
import 'package:fuodz/Bike/model/all_fav_model.dart';
import 'package:fuodz/constants/api.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'dart:convert';
import 'package:fuodz/services/auth.service.dart'; 

class AllFavoritesController extends GetxController {
  var isLoading = true.obs;
  var favorites = AllFavouriteModel().obs;

  @override
  void onInit() {
    super.onInit();
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    isLoading(true);
    try {
    var user = await AuthServices.getCurrentUser();
    var userId = user.id;
    
    var response = await http.get(Uri.parse('${Api.baseUrl}/user/$userId/favorites'));
    print("Favorites data: ${response.body}");

    if (response.statusCode == 200) {
      favorites.value = AllFavouriteModel.fromJson(json.decode(response.body));
      print("Favorites Status: ${response.statusCode}");
    } else {
      Get.snackbar('Error', 'Failed to load favorites', colorText: Colors.white, backgroundColor: Colors.black87);
    }
    } catch (e) {
      print(e);
      Get.snackbar('Error', 'Failed to load favorites', colorText: Colors.white, backgroundColor: Colors.black87);
    } finally {
      isLoading(false);
    }
  }
}
