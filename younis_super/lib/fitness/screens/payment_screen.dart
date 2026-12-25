
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/fitness_controller/PaymentController.dart';
import 'package:fuodz/fitness/models/subscription_response.dart';
import 'package:get/get.dart';

class PaymentScreen extends StatelessWidget {
  final SubscriptionModel? mSubscriptionModel;
  PaymentScreen({this.mSubscriptionModel});

  final PaymentController controller = Get.put(PaymentController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Payment Screen"),
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: controller.paymentList.length,
          itemBuilder: (context, index) {
            var payment = controller.paymentList[index];
            return ListTile(
              // title: Text(payment.type),
              subtitle: Text("Payment Key: ${controller.stripPaymentKey.value}"),  // Just an example, modify as needed
              onTap: () {
                // Handle payment selection and process payment
              },
            );
          },
        );
      }),
    );
  }
}

