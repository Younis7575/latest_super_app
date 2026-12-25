import 'package:fuodz/bike_rental/model/explore_modal.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'dart:convert'; 

class RExploreController extends GetxController {
  var exploreModal = ExploreModal(
    responseCode: '',
    result: '',
    responseMsg: '',
    featureCar: [],
  ).obs;

  final String apiUrl = '${Config.baseUrl + Config.explore}'; 

  @override
  void onInit() {
    super.onInit();
    fetchExploreData();
  }

  void fetchExploreData() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        // Parse the JSON response
        exploreModal.value = exploreModalFromJson(response.body);
      } else {
        // Handle the error if the response is not 200
        exploreModal.value = ExploreModal(
          responseCode: response.statusCode.toString(),
          result: 'Error',
          responseMsg: 'Failed to load data',
          featureCar: [],
        );
      }
    } catch (e) {
      // Handle any exceptions
      exploreModal.value = ExploreModal(
        responseCode: '500',
        result: 'Error',
        responseMsg: 'An error occurred: $e',
        featureCar: [],
      );
    }
  }
}
