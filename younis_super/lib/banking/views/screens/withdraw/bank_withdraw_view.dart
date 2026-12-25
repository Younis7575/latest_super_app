import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/banking/data/controller/withdraw/bank_withdraw_controller.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';

class BankWithdrawView extends StatelessWidget {
  final BankWithdrawController controller = Get.put(BankWithdrawController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
         backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Withdraw',
          style:
              TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: GetBuilder<BankWithdrawController>(builder: (controller) {
                // if (controller.isLoading.value) {
                //   return Center(child: CircularProgressIndicator());
                // } else if (controller.withdraw.value.data == null ||
                //     controller.withdraw.value.data!.isEmpty) {
                //   return Center(child: Text('No transactions available',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),));
                // } else {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: List.generate(
                      controller.withdraw.value.data?.length ?? 0,
                      (index) {
                        final transaction =
                            controller.withdraw.value.data![index];
                        return CutCard(
                          painter: RectangleCard(),
                          child: Card(
                             color: PaintColor.tranColor,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero),
                            margin: EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 16.0),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('User ID: ',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .color)),
                                      Text(
                                        ' ${transaction.userId}',
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .color),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Amount: ',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .color)),
                                      Text(
                                        ' ${transaction.amount}',
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .color),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Status: ',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .color)),
                                      Text(
                                        '${transaction.status}',
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .color),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Time: ',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .color)),
                                      Text(
                                        ' ${transaction.createdAt}',
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .color),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
                //   }
              }),
            ),
          ],
        ),
      ),
    );
  }
}
