import 'dart:convert';
import 'package:fuodz/Bike/model/bike_search_model.dart';
import 'package:fuodz/constants/api.dart'; 
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;

class BikeSearchController extends GetxController {
  var isLoading = false.obs;
  var bikeSearchModel = BikeSearchModel().obs;

  Future<void> searchBikes(String query) async {
    isLoading.value = true;
    try {
    // final String apiUrl = 'https://glover.edentech.online/Search_bikes_result';

    // try {
    
      final response = await http.post(
        Uri.parse(('${Api.baseUrl}/Search_bikes_result')),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'search_query': query}),  
      );

      if (response.statusCode == 200) {
        bikeSearchModel.value = BikeSearchModel.fromJson(jsonDecode(response.body));
      } else {
        // Handle error
        bikeSearchModel.value = BikeSearchModel(message: 'Error fetching data');
      }
    // } catch (e) {
    //   // Handle exception
    //   bikeSearchModel.value = BikeSearchModel(message: 'Exception: $e');
    // } finally {
    } catch (e) {
      bikeSearchModel.value = BikeSearchModel(message: 'Error fetching data');
    } finally {
      isLoading.value = false;
    }
    // }
  }
}
