import 'dart:convert';
import 'package:get/get.dart';
import 'package:fuodz/fitness/models/progress_setting_model.dart';
import 'package:fuodz/fitness/extensions/shared_pref.dart';
import 'package:fuodz/fitness/models/user_response.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';

class UserStore extends GetxController {
  // User Properties
  var isLoggedIn = false.obs;
  var userId = 0.obs;
  var email = ''.obs;
  var password = ''.obs;
  var fName = ''.obs;
  var lName = ''.obs;
  var profileImage = ''.obs;
  var token = ''.obs;
  var username = ''.obs;
  var displayName = ''.obs;
  var phoneNo = ''.obs;
  var gender = ''.obs;
  var age = ''.obs;
  var height = ''.obs;
  var weight = ''.obs;
  var weightUnit = ''.obs;
  var heightUnit = 'feet'.obs;
  var isSubscribe = 0.obs;
  var subscriptionDetail = Rx<SubscriptionDetail?>(null);
  var termsCondition = ''.obs;
  var currencySymbol = ''.obs;
  var currencyCode = ''.obs;
  var currencyPosition = ''.obs;
  var oneSignalAppID = ''.obs;
  var onesignalRestApiKey = ''.obs;
  var admobBannerId = ''.obs;
  var admobInterstitialId = ''.obs;
  var admobBannerIdIos = ''.obs;
  var admobInterstitialIdIos = ''.obs;
  var chatGptApiKey = ''.obs;
  var privacyPolicy = ''.obs;
  var mProgressList = <ProgressSettingModel>[].obs;

  Future<void> updateProgress(ProgressSettingModel data) async {
    if (mProgressList.any((element) => element.id == data.id)) {
      mProgressList.removeWhere((element) => element.id == data.id);
      mProgressList.add(data);
    } else {
      mProgressList.add(data);
    }

    // await setValue(PROGRESS_SETTINGS_DETAIL, jsonEncode(mProgressList));
  }

  Future<void> addAllProgressSettingsListItem(List<ProgressSettingModel> mProgress) async {
    mProgressList.addAll(mProgress);
  }

  Future<void> setTermsCondition(String val, {bool isInitialization = false}) async {
    termsCondition.value = val;
    // // if (!isInitialization) await setValue(TermsCondition, val);
  }

  Future<void> setCurrencyCodeID(String val, {bool isInitialization = false}) async {
    currencySymbol.value = val;
    // // if (!isInitialization) await setValue(CurrencySymbol, val);
  }

  Future<void> setCurrencyCode(String val, {bool isInitialization = false}) async {
    currencyCode.value = val;
    // // if (!isInitialization) await setValue(CurrencyCode, val);
  }

  Future<void> setCurrencyPositionID(String val, {bool isInitialization = false}) async {
    currencyPosition.value = val;
    // // if (!isInitialization) await setValue(CurrencyPosition, val);
  }

  Future<void> setOneSignalAppID(String val, {bool isInitialization = false}) async {
    oneSignalAppID.value = val;
    // // if (!isInitialization) await setValue(OneSignalAppID, val);
  }

  Future<void> setOnesignalRestApiKey(String val, {bool isInitialization = false}) async {
    onesignalRestApiKey.value = val;
    // if (!isInitialization) await setValue(OnesignalRestApiKey, val);
  }

  Future<void> setAdmobBannerId(String val, {bool isInitialization = false}) async {
    admobBannerId.value = val;
    // if (!isInitialization) await setValue(AdmobBannerId, val);
  }

  Future<void> setAdmobInterstitialId(String val, {bool isInitialization = false}) async {
    admobInterstitialId.value = val;
    // if (!isInitialization) await setValue(AdmobInterstitialId, val);
  }

  Future<void> setAdmobBannerIdIos(String val, {bool isInitialization = false}) async {
    admobBannerIdIos.value = val;
    // if (!isInitialization) await setValue(AdmobBannerIdIos, val);
  }

  Future<void> setAdmobInterstitialIdIos(String val, {bool isInitialization = false}) async {
    admobInterstitialIdIos.value = val;
    // if (!isInitialization) await setValue(AdmobInterstitialIdIos, val);
  }

  Future<void> setChatGptApiKey(String val, {bool isInitialization = false}) async {
    chatGptApiKey.value = val;
    // if (!isInitialization) await setValue(ChatGptApiKey, val);
  }

  Future<void> setPrivacyPolicy(String val, {bool isInitialization = false}) async {
    privacyPolicy.value = val;
    // if (!isInitialization) await setValue(PrivacyPolicy, val);
  }

  Future<void> setSubscriptionDetail(SubscriptionDetail val, {bool isInitialization = false}) async {
    subscriptionDetail.value = val;
    // if (!isInitialization) await setValue(SUBSCRIPTION_DETAIL, jsonEncode(val));
  }

  Future<void> setSubscribe(int val, {bool isInitialization = false}) async {
    isSubscribe.value = val;
    // if (!isInitialization) await setValue(IS_SUBSCRIBE, val);
  }

  Future<void> setHeightUnit(String val, {bool isInitialization = false}) async {
    heightUnit.value = val;
    // if (!isInitialization) await setValue(HEIGHT_UNIT, val);
  }

  Future<void> setWeightUnit(String val, {bool isInitialization = false}) async {
    weightUnit.value = val;
    // if (!isInitialization) await setValue(WEIGHT_UNIT, val);
  }

  Future<void> setWeight(String val, {bool isInitialization = false}) async {
    weight.value = val;
    // if (!isInitialization) await setValue(WEIGHT, val);
  }

  Future<void> setHeight(String val, {bool isInitialization = false}) async {
    height.value = val;
    // if (!isInitialization) await setValue(HEIGHT, val);
  }

  Future<void> setAge(String val, {bool isInitialization = false}) async {
    age.value = val;
    // if (!isInitialization) await setValue(AGE, val);
  }

  Future<void> setGender(String val, {bool isInitialization = false}) async {
    gender.value = val;
    // if (!isInitialization) await setValue(GENDER, val);
  }

  Future<void> setPhoneNo(String val, {bool isInitialization = false}) async {
    phoneNo.value = val;
    // if (!isInitialization) await setValue(PHONE_NUMBER, val);
  }

  Future<void> setDisplayName(String val, {bool isInitialization = false}) async {
    displayName.value = val;
    // if (!isInitialization) await setValue(DISPLAY_NAME, val);
  }

  Future<void> setUsername(String val, {bool isInitialization = false}) async {
    username.value = val;
    // if (!isInitialization) await setValue(USERNAME, val);
  }

  Future<void> setToken(String val, {bool isInitialization = false}) async {
    token.value = val;
    // if (!isInitialization) await setValue(TOKEN, val);
  }

  Future<void> setUserImage(String val, {bool isInitialization = false}) async {
    profileImage.value = val;
    // if (!isInitialization) await setValue(USER_PROFILE_IMG, val);
  }

  Future<void> setUserID(int val, {bool isInitialization = false}) async {
    userId.value = val;
    // if (!isInitialization) await setValue(USER_ID, val);
  }

  Future<void> setLogin(bool val, {bool isInitializing = false}) async {
    isLoggedIn.value = val;
    // if (!isInitializing) await setValue(IS_LOGIN, val);
  }

  Future<void> setFirstName(String val, {bool isInitialization = false}) async {
    fName.value = val;
    // if (!isInitialization) await setValue(FIRSTNAME, val);
  }

  Future<void> setLastName(String val, {bool isInitialization = false}) async {
    lName.value = val;
    // if (!isInitialization) await setValue(LASTNAME, val);
  }

  Future<void> setUserEmail(String val, {bool isInitialization = false}) async {
    email.value = val;
    // if (!isInitialization) await setValue(EMAIL, val);
  }

  Future<void> setUserPassword(String val, {bool isInitialization = false}) async {
    password.value = val;
    // if (!isInitialization) await setValue(PASSWORD, val);
  }

  Future<void> clearUserData() async {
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
  }
}
