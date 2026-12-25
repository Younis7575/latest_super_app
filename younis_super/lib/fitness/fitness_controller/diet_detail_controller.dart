import 'package:get/get.dart';
import '../models/diet_response.dart';
import '../network/rest_api.dart';
import '../utils/app_common.dart';

class DietDetailController extends GetxController {
  var isLoading = false.obs;
  var isFavorite = 0.obs;

  void setDiet(int? id) async {
    isLoading.value = true;
    Map req = {"diet_id": id};
    try {
      final value = await setDietFavApi(req);
      toast(value.message);
      isFavorite.value = isFavorite.value == 1 ? 0 : 1; // Toggle favorite status
    } catch (e) {
      // Handle error
    } finally {
      isLoading.value = false;
    }
  }
}
