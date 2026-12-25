import 'dart:developer';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/tickets/models/ticket_movie_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TicketMoviesController extends GetxController {
  var subcategoriesDetail = TicketMoviesModel().obs; 
  var isLoading = true.obs;
  RxInt categoryId = 0.obs;

  @override
  void onInit() {
    super.onInit();
  }

  // fetchTecketMovie(id) async {
  //   isLoading.value = true;
  //   log('Fetching movies for category id = $id');
  //   var response = await http.get(Uri.parse(Api.baseUrl + '/getmovies/35'));
  //   var jsonResponse = jsonDecode(response.body);

  //   subcategoriesDetail.value = TicketMoviesModel.fromJson(jsonResponse);
  // }
  fetchTecketMovie(id) async {
  isLoading.value = true;
  try {
    log('Fetching movies for category id = $id');
    var response = await http.get(Uri.parse(Api.baseUrl + '/getmovies/$id'));
    
    if (response.statusCode == 200) {
      var jsonResponse = jsonDecode(response.body);
      log('JSON Response: $jsonResponse');
      
      subcategoriesDetail.value = TicketMoviesModel.fromJson(jsonResponse);
    } else {
      throw Exception('Failed to load data');
    }
  } catch (e) {
    log('Error: $e');
  } finally {
    isLoading.value = false;
  }
}

}
