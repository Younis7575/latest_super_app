import 'package:fuodz/fitness/utils/app_constants.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/extensions/shared_pref.dart';

class AboutAppController extends GetxController {
  // Observables to hold the state
  var isPrivacyPolicyAvailable = false.obs;
  var isTermsAvailable = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Check for availability of the privacy policy and terms of service
    checkAvailability();
  }

  void checkAvailability() {
    // isPrivacyPolicyAvailable.value = getStringAsync(PRIVACY_POLICY).isNotEmpty;
    // isTermsAvailable.value = getStringAsync(TERMS_SERVICE).isNotEmpty;
  }
}
