import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;
import 'package:fuodz/constants/api.dart'; 
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fuodz/social/util/shared_prefs.dart'; 
import 'package:fuodz/social/util/shared_prefs.dart'; 
import '../../model/dashboard/new_latest_transaction_model.dart';

class LatestNewTransactionController extends GetxController {
  var transactions = NewLatestTransactionModel(data: []).obs;
   var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    newLatestTransaction();
  }

  newLatestTransaction() async {
    try {
      var appId = await SharedPrefs().getAppId();
      print('App ID: $appId');
      var response = await http.get(Uri.parse(Api.baseUrl + '/transfer/get/12'),
          headers: await ownServerAuth(Api.baseUrl + '/transfer/get/12'));
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      if (response.statusCode == 200) {
        var jsonResponse = jsonDecode(response.body);
        transactions.value = NewLatestTransactionModel.fromJson(jsonResponse);
        update();
      } else {
        print('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
    }finally {
      isLoading.value = false;  
    }
  }
}


 
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import '../../model/dashboard/new_latest_transaction_model.dart';
 

// class TransactionController extends GetxController {
//   // List to store the fetched transactions
//   var transactions = <Datum>[].obs;
//   // Loading indicator
//   // var isLoading = true.obs;

//   @override
//   void onInit() {
//     fetchTransactions();
//     super.onInit();
//   }

//   // Function to fetch transactions from API
//   Future<void> fetchTransactions() async {
//     // isLoading(true);
//     // try {
//     final response =
//         await http.get(Uri.parse(Api.baseUrl + '/transfer/get/12'));

//     if (response.statusCode == 200) {
//       var jsonData = jsonDecode(response.body);
//       var transactionData = NewLatestTransactionModel.fromJson(jsonData);
//       transactions.value = transactionData.data;
//     } else {
//       Get.snackbar('Error', 'Failed to load transactions');
//     }
//     // } catch (e) {
//     //   Get.snackbar('Error', 'Something went wrong: $e');
//     // } finally {
//     //   isLoading(false);
//     // }
//   }
// }