

import 'package:fuodz/banking/data/model/deposit/bank_deposit_model.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/social/util/shared_prefs.dart'; 
import 'package:get/get.dart'; 
import 'package:http/http.dart' as http; 
import 'dart:convert';  

class BankDepositeController extends GetxController {
  var deposit = BankDepositeModel().obs;
  // var isLoading = true.obs;
  // get bankDepositeModel => null;


  @override
  void onInit() {
    super.onInit();
    fetchBankDeposit();
  }

  void fetchBankDeposit() async {
    // try {
    //   isLoading(true);
      try {
      var appId = await SharedPrefs().getAppId();
      print('App ID: $appId');
      var response = await http.get(Uri.parse(Api.baseUrl + '/deposit/get/12'),
          headers: await ownServerAuth(Api.baseUrl + '/deposit/get/12'));
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      if (response.statusCode == 200) { 
        var jsonResponse = jsonDecode(response.body);
        deposit.value= BankDepositeModel.fromJson(jsonResponse);
        update(); 
        // throw Exception('Failed to load data');
      }
      } catch (e) {
        print('Error: $e');
      }
    // } catch (e) 
    // { 
    //   isLoading(false);
    //   print('Error: $e');
    // }
  }
}
