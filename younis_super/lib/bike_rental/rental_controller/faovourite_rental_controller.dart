import 'package:fuodz/utils/safe.dart';
import 'dart:convert';
import 'package:fuodz/bike_rental/model/favorite_modal.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
 

class FavoriteRentalController extends GetxController {
  RxBool isLoading = true.obs;
  Rx<FavoriteModal?> favo = Rx<FavoriteModal?>(null);
  RxBool isLike = false.obs;
  RxBool isDarkMode = false.obs; // Dark mode state

  String? userId;
  String? cId;
  String? lat;
  String? long;

  @override
  void onInit() {
    super.onInit();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    await latMap();
    // await getValidate();
    getDarkModeFromPreferences();
  }

  Future<void> latMap() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    lat = preferences.getString('lats');
    long = preferences.getString('longs');
  }

  Future<void> getValidate() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    // userId = jsonDecode(sharedPreferences.getString('UserLogin')!)['id'];
    // cId = jsonDecode(sharedPreferences.getString('lId'));
    await favCar(userId, cId);
  }

  Future<void> favCar(String? uid, String? cityId) async {
    isLoading(true);
    Map<String, dynamic> body = {
      "uid": uid,
      "lats": lat,
      "longs": long,
      "cityid": cityId,
    };
    try {
      var response = await http.post(
        Uri.parse(Config.baseUrl + Config.uFavCar),
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode == 200) {
        favo.value = favoriteModalFromJson(response.body);
      }
    } catch (e) {
      print("Error fetching favorite cars: $e");
    } finally {
      isLoading(false);
    }
  }

  Future<void> removeFavorite(String? carId) async {
    Map<String, dynamic> body = {
      "uid": userId,
      "car_id": carId,
    };
    try {
      var response = await http.post(
        Uri.parse(Config.baseUrl + Config.uFav),
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      );
      var data = jsonDecode(response.body);
      if (data['ResponseCode'] == '200') {
        await favCar(userId, cId);
        isLike.toggle();
        Fluttertoast.showToast(msg: Safe.str(data['ResponseMsg']));
      } else {
        Fluttertoast.showToast(msg: Safe.str(data['ResponseMsg']));
      }
    } catch (e) {
      print("Error removing favorite: $e");
    }
  }

  // Manage dark mode from preferences
  Future<void> getDarkModeFromPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool? isDark = prefs.getBool("isDarkMode");
    isDarkMode.value = isDark ?? false;
  }

  void toggleDarkMode() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isDarkMode.value = !isDarkMode.value;
    await prefs.setBool("isDarkMode", isDarkMode.value);
  }
}
