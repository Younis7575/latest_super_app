 
import 'package:fuodz/banking/data/model/transfer/bank_transfer_model.dart';
// import 'package:fuodz/banking/data/model/withdraw/bank_withdraw_model.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;
import 'package:fuodz/constants/api.dart'; 
import 'package:fuodz/social/util/shared_prefs.dart'; 
import 'package:get/get.dart'; 
import 'package:http/http.dart' as http; 
import 'dart:convert';  

class Bank_Transfer_Controller extends GetxController {
  var transfer = Bank_Transfer_Model().obs; 


  @override
  void onInit() {
    super.onInit();
    fetchBankTransfer();
  }

  void fetchBankTransfer() async {
    try {
      var appId = await SharedPrefs().getAppId();
      print('App ID: $appId');
      var response = await http.get(Uri.parse(Api.baseUrl + '/transfer/get/12'),
          headers: await ownServerAuth(Api.baseUrl + '/transfer/get/12'));
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      if (response.statusCode == 200) { 
        var jsonResponse = jsonDecode(response.body);
        transfer.value= Bank_Transfer_Model.fromJson(jsonResponse);
        update(); 
        throw Exception('Failed to load data');
      }
    } catch (e) 
    { 
      print('Error: $e');
    }
  }
}
