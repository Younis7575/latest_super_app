import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/banking/data/controller/deposit/bank_deposit_controller.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:get/get.dart';


class BankDepositeView extends StatelessWidget {
  final BankDepositeController controller = Get.put(BankDepositeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
       backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Deposit',
          style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
        ),
      ),
      body:  
          SingleChildScrollView(
            child: Column(
              children: [
             
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GetBuilder<BankDepositeController>(
                    builder: (controller) {
                      // if(controller.isLoading.value)
                      // {
                      //  return Center(child: CircularProgressIndicator());
                      // }else if (controller.deposit.value.data == null || controller.deposit.value.data!.isEmpty)
                      // {
                      // return Center(child: Text('No transactions available',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),));
                      // }else{
                      return Column(
                        children: List.generate(
                          controller.deposit.value.data?.length ?? 0,
                          (index) {
                            final transaction =
                                controller.deposit.value.data![index];
                            return CutCard(
                          painter: RectangleCard(),
                          child: Card(
                             color: PaintColor.tranColor,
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
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('User ID: ',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,color: Theme.of(context).textTheme.bodyMedium!.color,)),
                                          Text(' ${transaction.userId}',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('Amount: ',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,color: Theme.of(context).textTheme.bodyMedium!.color,)),
                                          Text(' ${transaction.amount}',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),),
                                        ],
                                      ),
                                     
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('Time: ',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,color: Theme.of(context).textTheme.bodyMedium!.color,)),
                                          Text(' ${transaction.createdAt}',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    // }
                    }
                  ),
                ),
              ],
            ),
          ),
       
    );
  }
}
