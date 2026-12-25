import 'package:fuodz/astrology/helpers/api_helper.dart';
import 'package:fuodz/astrology/models/astrology.dart';
import 'package:get/get.dart';


class AstrologyController extends GetxController {
  Rx<String> selectedSunSign = "".obs;
  Rx<String> selectedImage = "".obs;
  Rx<bool> isLight = true.obs;
  Rx<Astrology?> astrology = Rx(null);

  addSunShine({required sunSign, required image}) {
    selectedSunSign.value = sunSign;
    selectedImage.value = image;
  }

  void getAstrology(sunShine, day) async {
    try {
      Astrology astro =
          await ApiHelper.apiHelper.getAstrologyData(day: day, sunShine: sunShine);

      astrology.value = astro;
    } catch (e) {
      print('Error: $e');
    }
  }
}