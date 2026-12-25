import 'package:flutter/material.dart';
import 'package:fuodz/banking/data/controller/transfer/bank_transfer_controller.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/data/model/transfer/bank_transfer_model.dart';

class Bank_Transfer_View extends StatelessWidget {
  final Bank_Transfer_Controller controller = Get.put(Bank_Transfer_Controller());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Bank Transfer',
          style: TextStyle(color: AppColor.shimmerBaseColor),
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      ),
      body:  
         Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Container(width: 100, child: Text('User ID', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color, fontWeight: FontWeight.bold))),
                    SizedBox(width: 20),
                    Container(width: 100, child: Text('Sender ID', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color, fontWeight: FontWeight.bold))),
                    SizedBox(width: 20),
                    Container(width: 120, child: Text('Credit Amount', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color, fontWeight: FontWeight.bold))),
                    SizedBox(width: 20),
                    Container(width: 120, child: Text('Debit Amount', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color, fontWeight: FontWeight.bold))),
                    SizedBox(width: 20),
                    Container(width: 100, child: Text('Status', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color, fontWeight: FontWeight.bold))),
                    SizedBox(width: 20),
                    Container(width: 120, child: Text('Time', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color, fontWeight: FontWeight.bold))),
                  ],
                ),
              ),
            ),
            // Expanded ListView
            Expanded(
              child: ListView.builder(
                itemCount: controller.transfer.value.data?.length ?? 0,
                itemBuilder: (context, index) {
                  Data data = controller.transfer.value.data![index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Container(
                            width: 100,
                            child: Text(
                              data.id.toString(),
                              style: TextStyle(color: AppColor.shimmerBaseColor),
                            ),
                          ),
                          SizedBox(width: 20),
                          Container(
                            width: 100,
                            child: Text(
                              data.senderId.toString(),
                              style: TextStyle(color: AppColor.shimmerBaseColor),
                            ),
                          ),
                          SizedBox(width: 20),
                          Container(
                            width: 120,
                            child: Text(
                              data.isCredit.toString(),
                              style: TextStyle(color: AppColor.shimmerBaseColor),
                            ),
                          ),
                          SizedBox(width: 20),
                          Container(
                            width: 120,
                            child: Text(
                              data.isDebit.toString(),
                              style: TextStyle(color: AppColor.shimmerBaseColor),
                            ),
                          ),
                          SizedBox(width: 20),
                          Container(
                            width: 100,
                            child: Text(
                              data.status.toString(),
                              style: TextStyle(color: AppColor.shimmerBaseColor),
                            ),
                          ),
                          SizedBox(width: 20),
                          Container(
                            width: 120,
                            child: Text(
                              data.createdAt.toString(),
                              style: TextStyle(color: AppColor.shimmerBaseColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
  
    );
  }
}







// import 'package:flutter/material.dart';
// import 'package:fuodz/banking/data/controller/transfer/bank_transfer_controller.dart';
// import 'package:fuodz/constants/app_colors.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/banking/data/model/transfer/bank_transfer_model.dart';

// class Bank_Transfer_View extends StatelessWidget {
//   final Bank_Transfer_Controller controller = Get.put(Bank_Transfer_Controller());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Bank Transfer',
//           style: TextStyle(color: AppColor.shimmerBaseColor),
//         ),
//         backgroundColor: PaintColor.PaintBlue,
//       ),
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage("assets/background/my_image.png"),
//             fit: BoxFit.cover,
//           ),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header row
//             Padding(
//               padding: const EdgeInsets.all(15.0),
//               child: SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: Row(
//                   children: [
//                     Container(width: 100, child: Text('User ID', style: TextStyle(color: PaintColor.PaintNeon, fontWeight: FontWeight.bold))),
//                     SizedBox(width: 20),
//                     Container(width: 100, child: Text('Sender ID', style: TextStyle(color: PaintColor.PaintNeon, fontWeight: FontWeight.bold))),
//                     SizedBox(width: 20),
//                     Container(width: 120, child: Text('Credit Amount', style: TextStyle(color: PaintColor.PaintNeon, fontWeight: FontWeight.bold))),
//                     SizedBox(width: 20),
//                     Container(width: 120, child: Text('Debit Amount', style: TextStyle(color: PaintColor.PaintNeon, fontWeight: FontWeight.bold))),
//                     SizedBox(width: 20),
//                     Container(width: 100, child: Text('Status', style: TextStyle(color: PaintColor.PaintNeon, fontWeight: FontWeight.bold))),
//                     SizedBox(width: 20),
//                     Container(width: 120, child: Text('Time', style: TextStyle(color: PaintColor.PaintNeon, fontWeight: FontWeight.bold))),
//                   ],
//                 ),
//               ),
//             ),
//             // Expanded ListView
//             Expanded(
//               child: SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: Container(
//                   child: Obx(
//                     () => ListView.builder(
//                       scrollDirection: Axis.vertical,
//                       itemCount: controller.transfer.value.data?.length ?? 0,
//                       itemBuilder: (context, index) {
//                         Data data = controller.transfer.value.data![index];
//                         return Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//                           child: Row(
//                             children: [
//                               Container(
//                                 width: 100,
//                                 child: Text(
//                                   data.id.toString(),
//                                   style: TextStyle(color: AppColor.shimmerBaseColor),
//                                 ),
//                               ),
//                               SizedBox(width: 20),
//                               Container(
//                                 width: 100,
//                                 child: Text(
//                                   data.senderId.toString(),
//                                   style: TextStyle(color: AppColor.shimmerBaseColor),
//                                 ),
//                               ),
//                               SizedBox(width: 20),
//                               Container(
//                                 width: 120,
//                                 child: Text(
//                                   data.isCredit.toString(),
//                                   style: TextStyle(color: AppColor.shimmerBaseColor),
//                                 ),
//                               ),
//                               SizedBox(width: 20),
//                               Container(
//                                 width: 120,
//                                 child: Text(
//                                   data.isDebit.toString(),
//                                   style: TextStyle(color: AppColor.shimmerBaseColor),
//                                 ),
//                               ),
//                               SizedBox(width: 20),
//                               Container(
//                                 width: 100,
//                                 child: Text(
//                                   data.status.toString(),
//                                   style: TextStyle(color: AppColor.shimmerBaseColor),
//                                 ),
//                               ),
//                               SizedBox(width: 20),
//                               Container(
//                                 width: 120,
//                                 child: Text(
//                                   data.createdAt.toString(),
//                                   style: TextStyle(color: AppColor.shimmerBaseColor),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
