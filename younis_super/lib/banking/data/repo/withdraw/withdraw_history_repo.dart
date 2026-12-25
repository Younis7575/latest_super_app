import 'package:fuodz/banking/core/utils/method.dart';
import 'package:fuodz/banking/core/utils/url.dart';
import 'package:fuodz/banking/data/model/global/response_model/response_model.dart';
import 'package:fuodz/banking/data/services/api_service.dart';

class WithdrawHistoryRepo {
  ApiClient apiClient;
  WithdrawHistoryRepo({required this.apiClient});

  Future<ResponseModel> getWithdrawHistoryData(int page,
      {String searchText = ""}) async {
    String url =
        "${UrlContainer.baseUrl}${UrlContainer.withdrawHistoryUrl}?page=$page&search=$searchText";
    ResponseModel responseModel =
        await apiClient.request(url, Method.getMethod, null, passHeader: true);
    return responseModel;
  }
}
