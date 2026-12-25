import 'package:fuodz/constants/api.dart'; 
import 'package:fuodz/tickets/models/ticket_category_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CategoryController extends GetxController {
  var categoriesDetail = CategoryModel().obs;

  @override
  void onInit() {
    super.onInit();
    fetchTicketCategory();
  }

  void fetchTicketCategory() async {
    // try {
    // var appId = await SharedPrefs().getAppId();
    // print('App ID: $appId');
    var response =
        await http.get(Uri.parse(Api.baseUrl + '/getcategories/10'));
    print('Response Ticket status: ${response.statusCode}');
    print('Response Ticket  body: ${response.body}');
    //if (response.statusCode == 200) {
    var jsonResponse = jsonDecode(response.body);
    categoriesDetail.value = CategoryModel.fromJson(jsonResponse);
    print('JsonResponse Ticket  body: $jsonResponse');
    update();
    // throw Exception('Failed to load data');
  }
  // } catch (e) {
  //   print('Error: $e');
  // }
}
