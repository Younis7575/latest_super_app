import 'package:fuodz/banking/core/utils/method.dart';
import 'package:fuodz/banking/core/utils/url.dart';
import 'package:fuodz/banking/data/model/global/response_model/response_model.dart';
import 'package:fuodz/banking/data/services/api_service.dart';
import 'package:fuodz/services/auth.service.dart';

class HomeRepo {
  ApiClient apiClient;

  HomeRepo({required this.apiClient});

  Future<ResponseModel> getData() async {
    var user = await AuthServices.getCurrentUser();
    String url =
        '${UrlContainer.baseUrl}${UrlContainer.dashBoardEndPoint}/${user.id}';
    ResponseModel response =
        await apiClient.request(url, Method.getMethod, null, passHeader: true);
    return response;
  }

  Future<dynamic> refreshGeneralSetting() async {
    String url =
        '${UrlContainer.baseUrl}${UrlContainer.generalSettingEndPoint}';
    ResponseModel response =
        await apiClient.request(url, Method.getMethod, null, passHeader: false);

    if (response.statusCode == 200) {
      // GeneralSettingsResponseModel model =
      //     GeneralSettingsResponseModel.fromJson(
      //         jsonDecode(response.responseJson));
      // if (model.status?.toLowerCase() == MyStrings.success.toLowerCase()) {
      //   apiClient.storeGeneralSetting(model);
      // }
    }
  }
}
