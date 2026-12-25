
// // import 'package:flutter/material.dart';
// // import 'package:fuodz/betting/app/modules/myBetScreen/mybet_controller.dart';
// // import 'package:get/get.dart'; 

// // class MyBetScreenData extends StatelessWidget {
// //   final BetLogController controller = Get.put(BetLogController());

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text('Bet Logs'),
// //       ),
// //       body: 
// //       // Obx(() {
// //         // if (controller.isLoading.value) {
// //         //   return Center(child: CircularProgressIndicator());
// //         // } else 
// //         // if (controller.betLogs.isEmpty) {
// //         //   return Center(child: Text('No bet logs available'));
// //         // } else {
// //         //   return 
// //           ListView.builder(
// //             itemCount: controller.betLogs.length,
// //             itemBuilder: (context, index) {
// //               final betLog = controller.betLogs[index];
// //               return Card(
// //                 margin: EdgeInsets.all(8.0),
// //                 child: Padding(
// //                   padding: const EdgeInsets.all(16.0),
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text('Bet ID: ${betLog.id}', style: TextStyle(fontWeight: FontWeight.bold)),
// //                       SizedBox(height: 8),
// //                       Text('Amount: ${betLog.investAmount}'),
// //                       Text('Status: ${betLog.status}'),
// //                       Text('Date: ${betLog.createdAt}'),
// //                     ],
// //                   ),
// //                 ),
// //               );
// //             },
// //           ),
// //         // }
// //       // }),
// //     );
// //   }
// // }


// // // import 'package:flutter/material.dart';
// // // import 'package:fuodz/betting/app/modules/myBetScreen/mybet_controller.dart';
// // // import 'package:get/get.dart';

// // // class MyBetScreenData extends StatelessWidget {
// // //   final BetLogController controller = Get.put(BetLogController());

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       appBar: AppBar(
// // //         title: Text('Bet Logs'),
// // //       ),
// // //       body: GetBuilder<BetLogController>(
// // //         init: controller,
// // //         builder: (controller) {
// // //           // if (controller.isLoading) {
// // //           //   return Center(child: CircularProgressIndicator());
// // //           // } else if (controller.betLogs.isEmpty) {
// // //           //   return Center(child: Text('No bet logs available'));
// // //           // } else {
// // //             return ListView.builder(
// // //               itemCount: controller.betLogs.length,
// // //               itemBuilder: (context, index) {
// // //                 final betLog = controller.betLogs[index];
// // //                 return Card(
// // //                   margin: EdgeInsets.all(8.0),
// // //                   child: Padding(
// // //                     padding: const EdgeInsets.all(16.0),
// // //                     child: Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         Text('Bet ID: ${betLog.id}', style: TextStyle(fontWeight: FontWeight.bold)),
// // //                         SizedBox(height: 8),
// // //                         Text('Amount: ${betLog.investAmount}'),
// // //                         Text('Status: ${betLog.status}'),
// // //                         Text('Date: ${betLog.createdAt}'),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 );
// // //               },
// // //             );
// // //           }
// // //         // },
// // //       ),
// // //     );
// // //   }
// // // }


// import 'package:flutter/material.dart';
// import 'package:fuodz/betting/app/modules/myBetScreen/mybet_controller.dart';
// import 'package:fuodz/betting/app/modules/my_bet_screen/controllers/my_bet_screen_controller.dart';
// import 'package:get/get.dart';

// class MyBetScreenData extends StatelessWidget {
//   final MyBetScreenController controller = Get.put(MyBetScreenController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Bet Logs'),
//       ),
//       body: GetBuilder<GetMyBetController>(
//         init: controller,
//         builder: (controller) {
//           if (controller.isLoading.isTrue) {
//             return Center(child: CircularProgressIndicator());
//           } else if (controller.myBetData.value.isEmpty) {
//             return Center(child: Text('No bet logs available'));
//           } else {
//             return ListView.builder(
//               itemCount: controller.betLogs.length,
//               itemBuilder: (context, index) {
//                 final betLog = controller.betLogs[index];
//                 return Card(
//                   margin: EdgeInsets.all(8.0),
//                   child: Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text('Bet ID: ${betLog.id}', style: TextStyle(fontWeight: FontWeight.bold)),
//                         SizedBox(height: 8),
//                         Text('Amount: ${betLog.investAmount}'),
//                         Text('Status: ${betLog.status}'),
//                         Text('Date: ${betLog.createdAt}'),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             );
//           }
//         },
//       ),
//     );
//   }
// }
