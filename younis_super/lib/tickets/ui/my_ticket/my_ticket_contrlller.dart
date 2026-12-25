// import 'package:fuodz/constants/api.dart';
// import 'package:fuodz/services/auth.service.dart';
// import 'package:fuodz/tickets/models/my_ticket_model.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert'; 

// class BookedTicketController extends GetxController {
//   Rx<BookedTicketModel?> ticket = Rx<BookedTicketModel?>(null);
//   // RxBool isLoading = false.obs;

//   // Fetch ticket details from the API
//   Future<void> fetchTicketDetails(int ticketId) async {
//     // isLoading.value = true;

//     // try {
//     var user = await AuthServices.getCurrentUser();
//       final response = await http.get(
//         Uri.parse("${Api.baseUrl}/tickets/$ticketId"),
//       );
//       print("Tick Resp ${response.body}");

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         ticket.value = BookedTicketModel.fromJson(data['data']);
//       } else {
//         Get.snackbar("Error", "Failed to fetch ticket details.");
//       } 
//   }
// }
