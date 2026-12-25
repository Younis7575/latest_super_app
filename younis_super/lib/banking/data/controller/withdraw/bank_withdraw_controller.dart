 
import 'package:fuodz/banking/data/model/withdraw/bank_withdraw_model.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;
import 'package:fuodz/constants/api.dart'; 
import 'package:get/get.dart'; 
import 'package:fuodz/social/util/shared_prefs.dart'; 
import 'package:http/http.dart' as http; 
import 'dart:convert';  

class BankWithdrawController extends GetxController {
  var withdraw = BankWithdrawModel().obs; 

  // var isLoading=true.obs;


  @override
  void onInit() {
    super.onInit();
    fetchBankWithdraw();
  }

  void fetchBankWithdraw() async {
    // try {
      // isLoading(true);
      try {
      var appId = await SharedPrefs().getAppId();
      print('App ID: $appId');
      var response = await http.get(Uri.parse(Api.baseUrl + '/withdrawels/get/12'),
          headers: await ownServerAuth(Api.baseUrl + '/withdrawels/get/12'));
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      if (response.statusCode == 200) { 
        var jsonResponse = jsonDecode(response.body);
        withdraw.value= BankWithdrawModel.fromJson(jsonResponse);
        update(); 
        // throw Exception('Failed to load data');
      }
      } catch (e) {
        print('Error: $e');
      }
    // } catch (e) 
    // { 
    //   isLoading (false);
    //   print('Error: $e');
    // }
  }
}
