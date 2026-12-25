// import 'dart:convert';

// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:fuodz/streaming/model/setting.dart';
// 
// String oneSignalUserId = '';

// class PrefService {
//   SharedPreferences? preferences;
//   static int userId = -1;

//   Future<void> init() async {
//     preferences = await SharedPreferences.getInstance();
//   }

//   Future<void> setBool({required String key, required bool value}) async {
//     await preferences?.setBool(key, value);
//   }

//   bool getBool({required String key}) {
//     return preferences?.getBool(key) ?? false;
//   }

//   Future<void> setString({required String key, required String value}) async {
//     await preferences?.setString(key, value);
//   }

//   String getString({required String key, dynamic deFault}) {
//     return preferences?.getString(key) ?? deFault;
//   }

//   Future<void> setStringList(
//       {required String key, required List<String> value}) async {
//     await preferences?.setStringList(key, value);
//   }

//   List<String> getStringList({required String key}) {
//     return preferences?.getStringList(key) ?? [];
//   }

//   Future<void> clearAll() async {
//     userId = -1;
//     await preferences?.remove(pUserData);
//     await preferences?.remove(pPassword);
//   }

//   UserData? getUserData() {
//     if (getString(key: pUserData, deFault: '').isNotEmpty) {
//       return UserData.fromJson(jsonDecode(getString(key: pUserData)));
//     } else {
//       return null;
//     }
//   }

//   AppData? getSettingData() {
//     if (getString(key: pAppData, deFault: '').isNotEmpty) {
//       return AppData.fromJson(jsonDecode(getString(key: pAppData)));
//     } else {
//       return null;
//     }
//   }
// }

// // Saved Key

// String pChangeThemeKey = 'ChangeTheme';
// String pPassword = 'password';
// String pUserData = 'userData';
// String pAppData = 'appData';
// String pLanguage = 'language';
// String pOnesignalPlayerId = 'oneSignalPlayerId';
