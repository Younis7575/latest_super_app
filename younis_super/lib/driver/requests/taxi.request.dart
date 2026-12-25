import 'package:fuodz/constants/driver_api.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/driver/models/order.dart';
import 'package:fuodz/services/http.service.dart';

class TaxiRequest extends HttpService {
  //
  Future<Order?> getOnGoingTrip() async {
    final apiResult = await get(
      "${DriverApi.currentTaxiBooking}",
    );
    //
    final apiResponse = ApiResponse.fromResponse(apiResult);
    //
    if (apiResponse.allGood) {
      //if there is order
      if (apiResponse.body is Map && apiResponse.body.containsKey("order")) {
        return Order.fromJson(apiResponse.body["order"]);
      } else {
        return null;
      }
    }

    //
    throw apiResponse.body;
  }

  //
  Future<ApiResponse> cancelTrip(int id) async {
    final apiResult = await get(
      "${DriverApi.cancelTaxiBooking}/$id",
    );
    //
    return ApiResponse.fromResponse(apiResult);
  }

  Future<ApiResponse> rateUser(
    int orderId,
    int userId,
    double newTripRating,
    String review,
  ) async {
    //
    final apiResult = await post(
      "${DriverApi.rating}",
      {
        //
        "user_id": userId,
        "order_id": orderId,
        "rating": newTripRating,
        "review": review,
      },
    );
    //
    return ApiResponse.fromResponse(apiResult);
  }

  Future<ApiResponse> rejectAssignment(int orderId, int driverId) async {
    //
    final apiResult = await post(
      "${DriverApi.rejectTaxiBookingAssignment}",
      {
        //
        "driver_id": driverId,
        "order_id": orderId,
      },
    );
    //
    return ApiResponse.fromResponse(apiResult);
  }
}
