import 'package:fuodz/banking/core/utils/method.dart';
import 'package:fuodz/banking/core/utils/url.dart';
import 'package:fuodz/banking/data/model/global/response_model/response_model.dart';
import 'package:fuodz/banking/data/services/api_service.dart';

class BalanceTransferRepo {
  ApiClient apiClient;
  BalanceTransferRepo({required this.apiClient});

  Future<ResponseModel> transferBalance(
      String username, String amount, String wallet) async {
    Map<String, String> map = {
      'username': username,
      'amount': amount,
      'wallet': wallet
    };
    String url = '${UrlContainer.baseUrl}${UrlContainer.balanceTransfer}';
    ResponseModel model =
        await apiClient.request(url, Method.postMethod, map, passHeader: true);
    return model;
  }
}
