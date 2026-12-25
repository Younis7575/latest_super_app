import 'package:fuodz/constants/api.dart';
import 'dart:async';
import 'package:fuodz/client/models/order.dart';

class OrderService {
  //

//Hnadle background message
  static Future<dynamic> openOrderPayment(Order order, dynamic vm) async {
    //
    if ((order.paymentMethod?.slug ?? "offline") != "offline") {
      return vm.openWebpageLink('${Api.host}/stripe?orderid=${order.code}');
      // return vm.openWebpageLink(order.paymentLink);
    } else {
      return vm.openExternalWebpageLink('${Api.host}/stripe?orderid=${order.code}');
      // return vm.openExternalWebpageLink(order.paymentLink);
    }
  }
}
