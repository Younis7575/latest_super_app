import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:fuodz/client/models/order.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/client/requests/order.request.dart';
import 'package:fuodz/client/view_models/orders.vm.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

class RecentOrderViewModel extends OrdersViewModel {
  //
  RecentOrderViewModel(BuildContext context, {this.vendorType})
      : super(context) {
    this.viewContext = context;
  }

  //
  VendorType? vendorType;
  OrderRequest orderRequest = OrderRequest();
  RefreshController refreshController = RefreshController();
  List<Order> orders = [];

  //
  fetchMyOrders({bool initialLoading = true}) async {
    setBusy(true);
    refreshController.refreshCompleted();
    var user = await AuthServices.getCurrentUser();
    // try {
    orders = await orderRequest.getOrders(
      params: {
        "user_id": user.id.toString(),
        if (vendorType != null) "vendor_type_id": vendorType!.id,
      },
    );
    clearErrors();


    setBusy(false);
  }
}
