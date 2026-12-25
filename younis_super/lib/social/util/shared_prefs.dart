import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';

class SharedPrefs {
  void setTutorialSeen() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('tutorialSeen', true);
  }

  Future<bool> getTutorialSeen() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('tutorialSeen') ?? false;
  }

  Future<bool> isDarkMode() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.get('darkMode') as bool? ?? true;
  }

  setDarkMode(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('darkMode', value);
  }

  void setBioMetricAuthStatus(bool status) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('bioMetricAuthStatus', status);
  }

  void setAppName(String name) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('appName', name);
  }
  // Function to save the appId in SharedPreferences
  void setAppId(int id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setInt('appId', id);
  }

  // Function to fetch the appId from SharedPreferences with validation
  Future<int?> getAppId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Fetch the appId value from SharedPreferences
    final String? appIdString = prefs.get('appId')?.toString();

    // Check if the value is null or empty and return null if invalid
    if (appIdString == null || appIdString.isEmpty) {
      debugPrint('AppId is null or empty'); // Debug log added
      return null; // Return null if the value is invalid
    }

    try {
      // Attempt to parse the appId string to an integer
      return int.parse(appIdString);
    } catch (e) {
      // Log an error if parsing fails
      debugPrint('Error parsing appId: $appIdString. Error: $e');
      return null; // Return null if parsing fails
    }
  }

  // void setAppId(int id) async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   prefs.setInt('appId', id);
  // }

  // Future<int> getAppId() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   return int.parse(prefs.get('appId').toString());
  // }

  Future<String> getAppName() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.get('appName').toString();
  }

  Future<bool> getBioMetricAuthStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('bioMetricAuthStatus') ?? false;
  }

  //Set/Get UserLoggedIn Status
  Future setAuthorizationKey(String authKey) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('authKey', authKey);
  }

  Future<String?> getAuthorizationKey() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.get('authKey') as String?;
  }

  void setFCMToken(String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('FCMToken', token);
  }

  Future<String?> getFCMToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.get('FCMToken') as String?;
  }

  void setVoipToken(String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('VOIPToken', token);
  }

  Future<String?> getVoipToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.get('VOIPToken') as String?;
  }

  void setWallpaper({required int roomId, required String wallpaper}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString(roomId.toString(), wallpaper);
  }

  Future<String> getWallpaper({required int roomId}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.get(roomId.toString()) as String? ??
        "assets/chatbg/chatbg3.jpg";
  }

  Future<String> getLanguageCode() async {
    return 'en';
  }

  void clearPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('authKey');
  }

  void setLanguage(String lang) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('language', lang);
  }

  Future<String> getLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.get('language') as String? ?? 'en';
  }

  Future<Locale> getLocale() async {
    // Get the user's preferred locale from the system settings
    var locale = WidgetsBinding.instance.window.locale;
    // Alternatively, you can use the device's current locale:
    // var locale = await findSystemLocale();
    return locale;
  }

  void setCallNotificationData(dynamic data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (data != null) {
      prefs.setString('notificationData', jsonEncode(data));
    } else {
      prefs.remove('notificationData');
    }
  }

  Future<dynamic> getCallNotificationData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonData = prefs.getString('notificationData');

    if (jsonData != null) {
      return jsonDecode(jsonData) as Map<String, dynamic>;
    }

    // If no data is found, return an empty map or null, depending on your requirements
    return null; // or return null;
  }

  void setAppleIdEmail(
      {required String forAppleId, required String email}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('${forAppleId}_email', email);
  }

  Future<String?> getAppleIdEmail({required String forAppleId}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.get('${forAppleId}_email') as String?;
  }

  void setAppleIdName(
      {required String forAppleId, required String email}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('${forAppleId}_name', email);
  }

  Future<String?> getAppleIdName({required String forAppleId}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.get('${forAppleId}_name') as String?;
  }
}
