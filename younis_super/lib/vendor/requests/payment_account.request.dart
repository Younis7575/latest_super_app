import 'package:fuodz/constants/vendor_api.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/vendor/models/payment_account.dart';
import 'package:fuodz/services/http.service.dart';

class PaymentAccountRequest extends HttpService {
  //
  Future<PaymentAccount> newPaymentAccount(Map<String, dynamic> payload) async {
    final apiResult = await post(VendorApi.paymentAccount, payload);
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return PaymentAccount.fromJson(apiResponse.body["data"]);
    }

    throw apiResponse.message!;
  }

  Future<ApiResponse> updatePaymentAccount(
      int id, Map<String, dynamic> payload) async {
    final apiResult = await patch(VendorApi.paymentAccount + "/$id", payload);
    return ApiResponse.fromResponse(apiResult);
  }

  Future<List<PaymentAccount>> paymentAccounts({int page = 1}) async {
    final apiResult = await get(
      VendorApi.paymentAccount,
      queryParameters: {"page": page},
    );

    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return (page == 0 ? apiResponse.body["data"] as List : apiResponse.data)
          .map((e) => PaymentAccount.fromJson(e))
          .toList();
    }

    throw apiResponse.message!;
  }

  //
  Future<ApiResponse> requestPayout(Map<String, dynamic> payload) async {
    final apiResult = await post(VendorApi.payoutRequest, payload);
    return ApiResponse.fromResponse(apiResult);
  }
}
