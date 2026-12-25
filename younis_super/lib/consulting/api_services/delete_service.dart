import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart' as dio_instance;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../user/controllers/general_controller.dart';
import 'header.dart';

deleteMethod(BuildContext context, String apiUrl, dynamic queryData,
    bool addAuthHeader, Function executionMethod
    // for performing functionalities
    ) async {
  dio_instance.Response response;
  dio_instance.Dio dio = dio_instance.Dio();

  setAcceptHeader(dio);
  setContentHeader(dio);

  // if (addAuthHeader &&
  //     Get.find<GeneralController>().storageBox.hasData('authToken')) {
  //   setCustomHeader(dio, 'Authorization',
  //       'Bearer ${Get.find<GeneralController>().storageBox.read('authToken')}');
  // }

  log('delete method api.... $apiUrl');
  log('queryData.... $queryData');
  try {
    final result = await InternetAddress.lookup('google.com');
    if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
      // Get.find<ApiController>().changeInternetCheckerState(true);
      try {
        response = await dio.delete(apiUrl, queryParameters: queryData);

        if (response.statusCode == 200) {
          log('response  ....  ${response.data}');
          executionMethod(context, true, response.data);

          return;
        }
        log('response   ....  $response');
        executionMethod(context, false, response.data);
      } on dio_instance.DioError catch (e) {
        log('Dio Error  ....  ${e.response}');
        executionMethod(context, false, e.response!.data);
      }
    }
  } on SocketException catch (_) {
    Get.find<GeneralController>().updateFormLoaderController(false);
    Get.snackbar('Error', 'Internet Not Connected! ', colorText: Colors.white, backgroundColor: Colors.black87);
    // Get.find<ApiController>().changeInternetCheckerState(false);
  }
}
