// import 'package:fuodz/fitness/utils/app_constants.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/fitness/extensions/shared_pref.dart';

// class AboutUsController extends GetxController {
//   var facebookUrl = ''.obs;
//   var instagramUrl = ''.obs;
//   var twitterUrl = ''.obs;
//   var linkedInUrl = ''.obs;

//   @override
//   void onInit() {
//     super.onInit();
//     loadSocialLinks();
//   }

//   void loadSocialLinks() {
//     facebookUrl.value = getStringAsync(FACEBOOK_URL);
//     instagramUrl.value = getStringAsync(INSTAGRAM_URL);
//     twitterUrl.value = getStringAsync(TWITTER_URL);
//     linkedInUrl.value = getStringAsync(LINKED_URL);
//   }

//   String getSiteCopyright() {
//     return getStringAsync(SITE_COPYRIGHT);
//   }

//   String getSiteDescription() {
//     return getStringAsync(SITE_DESCRIPTION);
//   }

//   String getContactEmail() {
//     return getStringAsync(CONTACT_EMAIL);
//   }

//   String getHelpSupport() {
//     return getStringAsync(HELP_SUPPORT);
//   }

//   String getContactNumber() {
//     return getStringAsync(CONTACT_NUMBER);
//   }
// }
