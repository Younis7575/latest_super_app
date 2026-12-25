import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/banking/data/controller/home/home_controller.dart';
import 'package:fuodz/banking/data/controller/home/new_latest_transaction_controller.dart';
import 'package:fuodz/banking/data/repo/home/home_repo.dart';
import 'package:fuodz/banking/data/services/api_service.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LatestNewTransactionView extends StatelessWidget {
  final LatestNewTransactionController transactionController =
      Get.put(LatestNewTransactionController());
  final ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: SharedPreferences.getInstance(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error loading shared preferences'));
        } else {
          final sharedPreferences = snapshot.data!;
          final homeRepo = HomeRepo(
              apiClient: ApiClient(sharedPreferences: sharedPreferences));
          final bankingHomeController =
              Get.put(BankingHomeController(repo: homeRepo));

          return Scaffold(
            backgroundColor: PaintColor.bgColor,
            appBar: AppBar(
              backgroundColor: PaintColor.appBarColor,
              title: Text('Home',
                  style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color)
                  ),
            ),
            body:
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20.0),
                        child: Center(
                          child: Text('Latest Transaction',
                              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,
                                  fontWeight: FontWeight.bold, fontSize: 20)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: GetBuilder<LatestNewTransactionController>(
                          builder: (controller) {
                            return Column(
                              children: List.generate(
                                controller.transactions.value.data.length,
                                (index) {
                                  final transaction =
                                      controller.transactions.value.data[index];
                                  return Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: CutCard(
                                      painter: RectangleCard(),
                                      child: Card(
                                        color:  PaintColor.tranColor,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                                        margin: EdgeInsets.symmetric(
                                            vertical: 8.0, horizontal: 16.0),
                                        child: Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text('Transaction ID: ',
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold ,color: Theme.of(context).textTheme.bodyMedium!.color,
                                                              )),
                                                  Text(' ${transaction.id}',
                                                      style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)),
                                                ],
                                              ),
                                           Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text('Sender: ',
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,color: Theme.of(context).textTheme.bodyMedium!.color,)),
                                                  Text(
                                                  ' ${transaction.usersender.isNotEmpty ? transaction.usersender[0].name ?? '' : ''}',
                                                  style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
                                                  ),
                                                ],
                                              ),

                                          Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text('Receiver ID: ',
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,color: Theme.of(context).textTheme.bodyMedium!.color,)),
                                                  Text(
                                                  ' ${transaction.reciverId ?? ''}',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),),
                                                ],
                                              ),
                                           Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text('Credit: ',
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,color: Theme.of(context).textTheme.bodyMedium!.color,)),
                                                  Text(
                                                  '  ${transaction.isCredit ?? ''}',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),),
                                                ],
                                              ),

                                          Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text('Debit: ',
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,color: Theme.of(context).textTheme.bodyMedium!.color,)),
                                                  Text(
                                                  '  ${transaction.isDebit ?? ''}',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),),
                                                ],
                                              ),

                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text('Status: ',
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,color: Theme.of(context).textTheme.bodyMedium!.color,)),
                                                  Text(
                                                  '  ${transaction.status ?? ''}',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),),
                                                ],
                                              ),
                                               Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text('Date: ',
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,color: Theme.of(context).textTheme.bodyMedium!.color,)),
                                                  Text(
                                                  '${transaction.createdAt != null ? DateFormat.yMd().format(transaction.createdAt!) : ''}',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),),
                                                ],
                                              ),

                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

          );
        }
      },
    );
  }
}





// class LatestNewTransactionView extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final TransactionController controller = Get.put(TransactionController());

//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Latest Transactions'),
//       ),
//       body: Obx(() {
//         // if (controller.) {
//         //   return Center(child: CircularProgressIndicator());
//         // } else if (controller.transactions.isEmpty) {
//         //   return Center(child: Text('No transactions found.'));
//         // } else {
//         return ListView.builder(
//           itemCount: controller.transactions.length,
//           itemBuilder: (context, index) {
//             var transaction = controller.transactions[index];
//             return ListTile(
//               title: Text('Transaction ID: ${transaction.id}'),
//               subtitle: Text('Sender: ${transaction.usersender[0].name}'),
//               trailing:
//                   Text(transaction.isCredit == "true" ? "Credit" : "Debit"),
//             );
//           },
//         );
//         //   }
//       }),
//     );
//   }
// }
