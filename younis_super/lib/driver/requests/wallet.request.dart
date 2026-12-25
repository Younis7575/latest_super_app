import 'package:fuodz/constants/driver_api.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/driver/models/wallet.dart';
import 'package:fuodz/client/models/wallet_transaction.dart';
import 'package:fuodz/services/http.service.dart';

class WalletRequest extends HttpService {
  //
  Future<Wallet> walletBalance() async {
    final apiResult = await get(DriverApi.walletBalance);
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return Wallet.fromJson(apiResponse.body);
    }

    throw "${apiResponse.message}";
  }

  Future<String> walletTopup(String amount) async {
    final apiResult = await post(DriverApi.walletTopUp, {"amount": amount});
    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return apiResponse.body["link"];
    }

    throw "${apiResponse.message}";
  }

  Future<List<WalletTransaction>> walletTransactions({int page = 1}) async {
    final apiResult = await get(DriverApi.walletTransactions,
        queryParameters: {"page": page});

    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return (apiResponse.body["data"] as List)
          .map((e) => WalletTransaction.fromJson(e))
          .toList();
    }

    throw "${apiResponse.message}";
  }

  Future<ApiResponse> transferBalanceRequest({
    required String amount,
    required int userId,
  }) async {
    final apiResult = await post(
      DriverApi.transferWalletBalance,
      {
        "user_id": userId,
        "amount": amount,
      },
    );
    return ApiResponse.fromResponse(apiResult);
  }
}
