
import 'package:fuodz/fitness/models/progress_setting_model.dart';
import 'package:fuodz/fitness/models/user_response.dart';
import 'package:get/get.dart';

class UserController extends GetxController {
  // Define your variables here
  RxBool isLoggedIn = false.obs;
  RxInt userId = 0.obs;
  RxString email = ''.obs;
  RxString password = ''.obs;
  RxString fName = ''.obs;
  RxString lName = ''.obs;
  RxString profileImage = ''.obs;
  RxString token = ''.obs;
  RxString username = ''.obs;
  RxString displayName = ''.obs;
  RxString phoneNo = ''.obs;
  RxString gender = ''.obs;
  RxString age = ''.obs;
  RxString height = ''.obs;
  RxString weight = ''.obs;
  RxString weightUnit = ''.obs;
  RxString heightUnit = ''.obs;
  RxInt isSubscribe = 0.obs;
  Rx<SubscriptionDetail> subscriptionDetail = SubscriptionDetail().obs;
  RxString termsCondition = ''.obs;
  RxString currencySymbol = ''.obs;
  RxString currencyCode = ''.obs;
  RxString currencyPosition = ''.obs;
  RxString oneSignalAppID = ''.obs;
  RxString onesignalRestApiKey = ''.obs;
  RxString admobBannerId = ''.obs;
  RxString admobInterstitialId = ''.obs;
  RxString admobBannerIdIos = ''.obs;
  RxString admobInterstitialIdIos = ''.obs;
  RxString chatGptApiKey = ''.obs;
  RxString privacyPolicy = ''.obs;
  RxList<ProgressSettingModel> mProgressList = <ProgressSettingModel>[].obs;

  // Define your functions here
  void setLogin(bool val) => isLoggedIn.value = val;
  void setUserID(int val) => userId.value = val;
  void setUserEmail(String val) => email.value = val;
  void setUserPassword(String val) => password.value = val;
  void setFirstName(String val) => fName.value = val;
  void setLastName(String val) => lName.value = val;
  void setUserImage(String val) => profileImage.value = val;
  void setToken(String val) => token.value = val;
  void setUsername(String val) => username.value = val;
  void setDisplayName(String val) => displayName.value = val;
  void setPhoneNo(String val) => phoneNo.value = val;
  void setGender(String val) => gender.value = val;
  void setAge(String val) => age.value = val;
  void setHeight(String val) => height.value = val;
  void setWeight(String val) => weight.value = val;
  void setWeightUnit(String val) => weightUnit.value = val;
  void setHeightUnit(String val) => heightUnit.value = val;
  void setSubscribe(int val) => isSubscribe.value = val;
  void setSubscriptionDetail(SubscriptionDetail val) =>
      subscriptionDetail.value = val;
  void setTermsCondition(String val) => termsCondition.value = val;
  void setCurrencySymbol(String val) => currencySymbol.value = val;
  void setCurrencyCode(String val) => currencyCode.value = val;
  void setCurrencyPosition(String val) => currencyPosition.value = val;
  void setOneSignalAppID(String val) => oneSignalAppID.value = val;
  void setOnesignalRestApiKey(String val) => onesignalRestApiKey.value = val;
  void setAdmobBannerId(String val) => admobBannerId.value = val;
  void setAdmobInterstitialId(String val) => admobInterstitialId.value = val;
  void setAdmobBannerIdIos(String val) => admobBannerIdIos.value = val;
  void setAdmobInterstitialIdIos(String val) =>
      admobInterstitialIdIos.value = val;
  void setChatGptApiKey(String val) => chatGptApiKey.value = val;
  void setPrivacyPolicy(String val) => privacyPolicy.value = val;
  void addProgressList(ProgressSettingModel val) => mProgressList.add(val);
  void clearUserData() {
    isLoggedIn.value = false;
    userId.value = 0;
    email.value = '';
    password.value = '';
    fName.value = '';
    lName.value = '';
    profileImage.value = '';
    token.value = '';
    username.value = '';
    displayName.value = '';
    phoneNo.value = '';
    gender.value = '';
    age.value = '';
    height.value = '';
    weight.value = '';
    weightUnit.value = '';
    heightUnit.value = '';
    isSubscribe.value = 0;
    // subscription Detail;.value = SubscriptionDetail();
    termsCondition.value = '';
    currencySymbol.value = '';
    currencyCode.value = '';
    currencyPosition.value = '';
    oneSignalAppID.value = '';
    onesignalRestApiKey.value = '';
    admobBannerId.value = '';
    admobInterstitialId.value = '';
    admobBannerIdIos.value = '';
    admobInterstitialIdIos.value = '';
    chatGptApiKey.value = '';
    privacyPolicy.value = '';
    mProgressList.clear();
  }
}