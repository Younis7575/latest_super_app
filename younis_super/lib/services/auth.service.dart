import 'dart:convert';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/driver/models/vehicle.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/services/firebase.service.dart';
import 'package:fuodz/services/http.service.dart';
import 'package:fuodz/services/location.service.dart';
import 'package:fuodz/vendor/models/vendor.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart';

import 'local_storage.service.dart';

class AuthServices {
  //
  static bool firstTimeOnApp() {
    return LocalStorageService.prefs?.getBool(AppStrings.firstTimeOnApp) ??
        true;
  }

  static firstTimeCompleted() async {
    await LocalStorageService.prefs?.setBool(AppStrings.firstTimeOnApp, false);
  }

  //save vendor info
  static Future<void> saveVendor(dynamic jsonObject) async {
    final userVendor = Vendor.fromJson(jsonObject);
    currentVendor = userVendor;
    try {
      await LocalStorageService.prefs!.setString(
        AppStrings.vendorKey,
        json.encode(
          userVendor.toJson(),
        ),
      );
    } catch (error) {
      print("Error vendor ==> $error");
    }
  }

  //firebase subscription
  static Future<void> subscribeToFirebaseTopic(
    String topic, {
    bool clear = false,
  }) async {
    if (clear) {
      List topics = [
        "v_${currentUser?.vendor_id}",
        "${currentUser?.role}",
      ];
      for (var topic in topics) {
        await FirebaseService().firebaseMessaging.unsubscribeFromTopic(topic);
      }
    }
    await FirebaseService().firebaseMessaging.subscribeToTopic(topic);
  }

  static Vendor? currentVendor;
  static Future<Vendor> getCurrentVendor({bool force = false}) async {
    if (currentVendor == null || force) {
      final vendorStringObject =
          await LocalStorageService.prefs!.getString(AppStrings.vendorKey);
      final vendorObject = json.decode(vendorStringObject!);
      currentVendor = Vendor.fromJson(vendorObject);
    }
    return currentVendor!;
  }

  //
  static bool authenticated() {
    return LocalStorageService.prefs?.getBool(AppStrings.authenticated) ??
        false;
  }

  static Future<bool> isAuthenticated() async {
    await LocalStorageService.rxPrefs?.write(
      AppStrings.authenticated,
      true,
      (value) {
        return value;
      },
    );
    return LocalStorageService.prefs!.setBool(AppStrings.authenticated, true);
  }

  // Token
  static Future<String> getAuthBearerToken() async {
    return LocalStorageService.prefs?.getString(AppStrings.userAuthToken) ?? "";
  }

  static Future<bool> setAuthBearerToken(token) async {
    return LocalStorageService.prefs!
        .setString(AppStrings.userAuthToken, token);
  }

  //Locale
  static String getLocale() {
    return LocalStorageService.prefs?.getString(AppStrings.appLocale) ?? "en";
  }

  static Future<bool> setLocale(language) async {
    return LocalStorageService.prefs!.setString(AppStrings.appLocale, language);
  }

  static Stream<bool?> listenToAuthState() {
    return LocalStorageService.rxPrefs!.getBoolStream(AppStrings.authenticated);
  }

  //
  //
  static User? currentUser;
  static Future<User> getCurrentUser({bool force = false}) async {
    if (currentUser == null || force) {
      final userStringObject = await LocalStorageService.prefs?.getString(
        AppStrings.userKey,
      );
      final userObject = json.decode(userStringObject ?? "{}");
      currentUser = User.fromJson(userObject);
    }
    return currentUser!;
  }

  static checkLoggedIn({bool force = false}) async {
    final userStringObject = await LocalStorageService.prefs?.getString(
      AppStrings.userKey,
    );
    final userObject = userStringObject ?? "{}";

    return userObject;
  }

  ///
  ///
  ///
  static Future<User?> saveUser(dynamic jsonObject,
      {bool reload = true}) async {
    final currentUser = User.fromJson(jsonObject);
    //the one kept in memory may still be the guest or the previous account
    AuthServices.currentUser = currentUser;
    try {
      await LocalStorageService.prefs?.setString(
        AppStrings.userKey,
        json.encode(
          currentUser.toJson(),
        ),
      );

      //subscribe to firebase topic
      FirebaseService().firebaseMessaging.subscribeToTopic("all");
      FirebaseService().firebaseMessaging.subscribeToTopic("${currentUser.id}");
      FirebaseService()
          .firebaseMessaging
          .subscribeToTopic("${currentUser.role}");
      FirebaseService().firebaseMessaging.subscribeToTopic("client");

      //log the new
      // if (reload) {
      //   await SplashViewModel(AppService().navigatorKey.currentContext!)
      //       .loadAppSettings();
      // }

      return currentUser;
    } catch (error) {
      return null;
    }
  }

  ///
  static Vehicle? driverVehicle;
  static Future<Vehicle?> getDriverVehicle({bool force = false}) async {
    if (driverVehicle == null || force) {
      final vehicleStringObject = await LocalStorageService.prefs!
          .getString(AppStrings.driverVehicleKey);
      //
      if (vehicleStringObject == null || vehicleStringObject.isEmpty) {
        driverVehicle = null;
      } else {
        final vehicleObject = json.decode(vehicleStringObject);
        driverVehicle = Vehicle.fromJson(vehicleObject);
      }
    }
    return driverVehicle;
  }

  ///
  ///
  ///
  static Future<Vehicle> saveVehicle(dynamic jsonObject) async {
    final driverVehicle = Vehicle.fromJson(jsonObject);
    AuthServices.driverVehicle = driverVehicle;
    try {
      //
      await LocalStorageService.prefs!.setString(
        AppStrings.driverVehicleKey,
        json.encode(
          driverVehicle.toJson(),
        ),
      );
      //sync vehicle data with free,is_online status with firebase

      return driverVehicle;
    } catch (error) {
      print("saveVehicle error ==> $error");
      throw error;
    }
  }

  ///
  //
  static Future<void> logout() async {
    await HttpService().getCacheManager().clearAll();
    await LocalStorageService.prefs?.clear();
    await LocalStorageService.rxPrefs?.clear();
    await LocalStorageService.prefs!.setBool(AppStrings.authenticated, false);
    await LocalStorageService.prefs?.setBool(AppStrings.firstTimeOnApp, false);
    FirebaseService().firebaseMessaging.unsubscribeFromTopic("all");
    FirebaseService()
        .firebaseMessaging
        .unsubscribeFromTopic("${currentUser?.id}");
    FirebaseService()
        .firebaseMessaging
        .unsubscribeFromTopic("${currentUser?.role}");
    currentUser = null;
    currentVendor = null;
    driverVehicle = null;
    FirebaseService().firebaseMessaging.unsubscribeFromTopic("client");
  }
}
