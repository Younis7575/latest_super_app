// import 'package:flutter/material.dart';
// import 'package:fuodz/tickets/ui/my_ticket/my_ticket_contrlller.dart';
// import 'package:get/get.dart'; 

// class BookedTicketView extends StatelessWidget {
//   final BookedTicketController controller = Get.put(BookedTicketController());

//   final int ticketId;

//   BookedTicketView({required this.ticketId});

//   @override
//   Widget build(BuildContext context) {
//     // Fetch ticket details when the view is initialized
//     controller.fetchTicketDetails(ticketId);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Ticket Details"),
//       ),
//       body: Obx(() {
//         // if (controller.isLoading.value) {
//         //   return const Center(child: CircularProgressIndicator());
//         // }

//         if (controller.ticket.value == null) {
//           return const Center(child: Text("No ticket data found."));
//         }

//         final ticket = controller.ticket.value!;

//         return SingleChildScrollView(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 "Ticket ID: ${ticket.id}",
//                 style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 8),
//               Text("User ID: ${ticket.userId}"),
//               Text("Chair: ${ticket.chair}"),
//               Text("History: ${ticket.history}"),
//               Text("Movie ID: ${ticket.movieId}"),
//               Text("Room ID: ${ticket.roomId}"),
//               Text("Session: ${ticket.session}"),
//               Text("Status: ${ticket.status}"),
//               const SizedBox(height: 8),
//               // if (ticket.formattedDateTime != null)
//               //   Text("Date & Time: ${ticket.formattedDateTime}"),
//               // if (ticket.photo != null)
//               //   Padding(
//               //     padding: const EdgeInsets.only(top: 16),
//               //     child: Image.network(ticket.photo!),
//               //   ),
//             ],
//           ),
//         );
//       }),
//     );
//   }
// }
