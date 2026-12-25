import 'dart:developer';
import 'dart:io';

import 'package:fuodz/consulting/api_services/header.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import 'package:fuodz/consulting/user/repositories/main_repo/main_logic.dart';
import 'package:fuodz/consulting/widgets/custom_dialog.dart';
import 'package:dio/dio.dart' as dio_instance;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_colors.dart';
import 'urls.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;

postMethod(
    BuildContext context,
    String apiUrl,
    dynamic postData,
    bool addAuthHeader,
    Function executionMethod // for performing functionalities
    ) async {
  dio_instance.Response response;
  dio_instance.Dio dio = dio_instance.Dio();

  setAcceptHeader(dio);
  setContentHeader(dio);
  dio.options.headers.addAll(await ownServerAuth(apiUrl));
  if (apiUrl == fcmService) {
    setCustomHeader(dio, 'Content-Type', 'application/json');
    setCustomHeader(dio, 'Authorization',
        'key=${Get.find<MainLogic>().getConfigCredentialModel.data!.firebase![0].value}');
  }
  log('post method api.... $apiUrl');
  try {
    final result = await InternetAddress.lookup('google.com');
    if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
      // Get.find<ApiController>().changeInternetCheckerState(true);

      try {
        response = await dio.post(apiUrl, data: postData);
        if (response.statusCode == 200) {
          // log('response  ....  ${response.data}');
          executionMethod(context, true, response.data);

          return;
        }
        // log('response   ....  $response');
        // executionMethod(context, false, {'status': null});
      } on dio_instance.DioError catch (e) {
        log('Dio Error  ....  ${e.response}');
        executionMethod(context, false, e.response!.data);

        if (e.response != null) {
        } else {}
      }
    }
  } on SocketException catch (_) {
    Get.find<GeneralController>().updateFormLoaderController(false);
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return CustomDialogBox(
            title: "Please Try Again",
            titleColor: AppColors.customDialogErrorColor,
            descriptions: 'Internet Not Connected!',
            text: "Ok",
            functionCall: () {
              Navigator.pop(context);
            },
            icon: Icons.error_outline_outlined,
          );
        });
    // Get.find<ApiController>().changeInternetCheckerState(false);
  }
}
