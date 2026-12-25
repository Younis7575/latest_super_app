import 'dart:developer';

import 'package:fuodz/constants/vendor_api.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/vendor/models/order.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/services/http.service.dart';

class OrderRequest extends HttpService {
  //
  Future<List<Order>> getOrders({
    int page = 1,
    String? status,
    String? type,
  }) async {
    final vendorId = (await AuthServices.getCurrentUser()).vendor_id;

    final apiResult = await get(
      VendorApi.orders,
      queryParameters: {
        "vendor_id": vendorId,
        "page": page,
        "status": status,
      },
    );
    log(apiResult.data.toString());
    //
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return apiResponse.data.map((jsonObject) {
        return Order.fromJson(jsonObject);
      }).toList();
    } else {
      throw apiResponse.message!;
    }
  }

  //
  Future<Order> getOrderDetails({required int id}) async {
    final apiResult = await get(VendorApi.orders + "/$id");
    //
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return Order.fromJson(apiResponse.body);
    } else {
      throw apiResponse.message!;
    }
  }

  //
  Future<Order> updateOrder({
    required int id,
    String status = "delivered",
  }) async {
    final apiResult = await patch(
      VendorApi.orders + "/$id",
      {
        "status": status,
      },
    );
    //
    final apiResponse = ApiResponse.fromResponse(apiResult);
    print("response ==> ${apiResponse.body}");
    if (apiResponse.allGood) {
      return Order.fromJson(apiResponse.body["order"]);
    } else {
      throw apiResponse.message!;
    }
  }

  //
  Future<Order> assignOrderToDriver({
    required int id,
    required int driverId,
    required String status,
  }) async {
    final apiResult = await patch(
      VendorApi.orders + "/$id",
      {
        "status": status,
        "driver_id": driverId,
      },
    );
    //
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return Order.fromJson(apiResponse.body["order"]);
    } else {
      throw apiResponse.message!;
    }
  }
}
