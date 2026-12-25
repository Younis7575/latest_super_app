import 'package:flutter/material.dart' show Colors;
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/betting/app/data/models/mybet_model.dart'; 
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fuodz/services/auth.service.dart';

class GetMyBetController extends GetxController {
  var isLoading = true.obs;
  var myBetData = Rxn<MyBetModel>();
  // var filteredLogs = <Log>[].obs;

  final String apiUrl = '${Api.host}/api/bet-log';

  @override
  void onInit() {
    fetchMyBets();
    super.onInit();
  }

  Future<void> fetchMyBets() async {
    // try {
      var user = await AuthServices.getCurrentUser();
      if (user == null) {
        Get.snackbar('Error', 'User not found', colorText: Colors.white, backgroundColor: Colors.black87);
        return;
      }

      isLoading(true);
      final response = await http.get(Uri.parse('$apiUrl/${user.id}'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        myBetData(MyBetModel.fromJson(data));
        // filterLogsByUserId(user.id);
      } else {
        Get.snackbar('Error', 'Failed to load data: ${response.statusCode}', colorText: Colors.white, backgroundColor: Colors.black87);
      }
    // } catch (e) {
    //   Get.snackbar('Error', e.toString());
    // } finally {
      isLoading(false);
    // }
  }

  // void filterLogsByUserId(int userId) {
  //   if (myBetData.value != null) {
  //     filteredLogs.value = myBetData.value!.logs.where((log) => log.userId == userId).toList();
  //   } else {
  //     filteredLogs.clear();
  //   }
  // }
}
