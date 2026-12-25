import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:fuodz/E-School/data/models/appConfiguration.dart';
import 'package:fuodz/E-School/data/models/feesSettings.dart';
import 'package:fuodz/E-School/data/repositories/systemInfoRepository.dart';

class AppConfigurationController extends GetxController {
  final SystemRepository _systemRepository;
  var appConfiguration = AppConfiguration.fromJson({}).obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  AppConfigurationController(this._systemRepository);


  Future<void> fetchAppConfiguration() async {
    isLoading.value = true;
    try {
      final appConfig = AppConfiguration.fromJson(
        await _systemRepository.fetchSettings(type: "app_settings") ?? {},
      );
      if (kDebugMode) {
        print("app config - $appConfig");
        print("session year - ${appConfig.sessionYear.feesDueDate}");
      }
      appConfiguration.value = appConfig;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  AppConfiguration getAppConfiguration() {
    return appConfiguration.value;
  }

  String getAppLink() {
    return Platform.isIOS
        ? appConfiguration.value.iosAppLink
        : appConfiguration.value.appLink;
  }

  String getAppVersion() {
    return Platform.isIOS
        ? appConfiguration.value.iosAppVersion
        : appConfiguration.value.appVersion;
  }

  bool appUnderMaintenance() {
    return appConfiguration.value.appMaintenance == "1";
  }

  bool forceUpdate() {
    return appConfiguration.value.forceAppUpdate == "1";
  }

  FeesSettings getFeesSettings() {
    return appConfiguration.value.feesSettings;
  }

  bool getOnlineFeesPaymentStatus() {
    return appConfiguration.value.isOnlineFeesPaymentEnabled == "1";
  }

  String fetchExamRules() {
    return appConfiguration.value.onlineExamRules;
  }
}
