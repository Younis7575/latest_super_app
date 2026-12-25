import 'package:get/get.dart';
import 'package:fuodz/fitness/models/body_part_response.dart';

class BodyPartController extends GetxController {
  var selectedBodyPart = BodyPartModel().obs; // Observable for the selected body part

  void selectBodyPart(BodyPartModel bodyPart) {
    selectedBodyPart.value = bodyPart; // Update the selected body part
    bodyPart.select = true;  
  }

  void deselectBodyPart() {
    selectedBodyPart.value.select = false;  
  }
}
