import 'package:get/get.dart';
import 'package:fuodz/betting/app/data/models/response/home_screen_model.dart';
import 'package:fuodz/betting/app/services/api_call_status.dart';
import 'package:fuodz/social/util/shared_prefs.dart'; 
import '../../../../utils/constants.dart';

import '../../../data/models/response/profile_model.dart';
import '../../../services/base_client.dart';

class DashboardScreenController extends GetxController {
  ApiCallStatus apiCallStatus = ApiCallStatus.loading;
  HomeScreenModel data = HomeScreenModel();
  ProfileModel profile = ProfileModel();
  RxString appName = ''.obs;

  int cateLengthFinder(int id) {
    int subCatLength = 0;
    data.subCategory!.forEach((element) {
      if (element.catId == id.toString()) {
        subCatLength++;
      }
    });

    return subCatLength;
  }

  getData() async {
    appName = (await SharedPrefs().getAppName()).obs;
    update();
    await BaseClient.safeApiCall(
      Constants.homeApiUrl,
      RequestType.get,
      // onLoading: () {
      //   apiCallStatus = ApiCallStatus.loading;
      //   update();
      // },
      onSuccess: (response) {
        data = HomeScreenModel.fromJson(response.data);

        apiCallStatus = ApiCallStatus.success;
        update();
      },
      onError: (error) {
        BaseClient.handleApiError(error);

        apiCallStatus = ApiCallStatus.error;
        update();
      },
    );
  }

  @override
  void onInit() {
    getData();
    super.onInit();
  }
}
