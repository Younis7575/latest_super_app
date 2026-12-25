import 'package:fuodz/betting/app/data/models/response/bet_log_model.dart';
import 'package:fuodz/payment_method/stripe_service.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../../utils/constants.dart';

import '../../../services/api_call_status.dart';
import '../../../services/base_client.dart';

class MyBetScreenController extends GetxController {
  ApiCallStatus apiCallStatus = ApiCallStatus.loading;
  BetLogModel betLogModel = BetLogModel();
  RefreshController refreshController = RefreshController();
  @override
  void onInit() {
    getBets();
    StripeService.initStripe();
    super.onInit();
  }

  loadBetsData() async {
    if (refreshController.isRefresh) {
      refreshController.refreshCompleted();
    }

    getBets();
  }

  getBets() async {
    String token = await AuthServices.getAuthBearerToken();
    // *) perform api call
    var user = await AuthServices.getCurrentUser();
    await BaseClient.safeApiCall(
      Constants.betLogApiUrl + '/${user.id}', // url, // url
      RequestType.get, // request type (get,post,delete,put)
      headers: {'Authorization': 'Bearer $token'},
      // onLoading: () {
      //   // *) indicate loading state
      //   apiCallStatus = ApiCallStatus.loading;
      //   update();
      // },
      onSuccess: (response) {
        // api done successfully
        betLogModel = BetLogModel.fromJson(response.data);
        // *) indicate success state
        apiCallStatus = ApiCallStatus.success;
        update();
      },
      // if you don't pass this method base client
      // will automaticly handle error and show message to user
      // onError: (error) {
      //   // show error message to user
      //   BaseClient.handleApiError(error);
      //   // *) indicate error status
      //   apiCallStatus = ApiCallStatus.error;
      //   update();
      // },
    );
  }
}
