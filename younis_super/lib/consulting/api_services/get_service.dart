// import 'dart:io';
// import 'package:dio/dio.dart' as dio_instance;
// import 'package:flutter/material.dart';
// import 'package:fuodz/consulting/config/app_colors.dart';
// import 'package:fuodz/consulting/widgets/custom_dialog.dart';

// getMethod(BuildContext context, String apiUrl, dynamic queryData,
//     bool addAuthHeader, Function executionMethod) async {
//   dio_instance.Response response;
//   dio_instance.Dio dio = dio_instance.Dio();

//   // if (addAuthHeader &&
//   //     Get.find<GeneralController>().storageBox.hasData('authToken')) {
//   //   setCustomHeader(dio, 'Authorization',
//   //       'Bearer ${Get.find<GeneralController>().storageBox.read('authToken')}');
//   //   setCustomHeader(dio, 'logged-in-as', 'customer');
//   // }
//   // log('Get Method Api $apiUrl ---->>>>');
//   // log('queryData $queryData ---->>>>');
//   // log('Get Token ${Get.find<GeneralController>().storageBox.read('authToken')}} ---->>>>');

//   try {
//     final result = await InternetAddress.lookup('google.com');
//     if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
//       // Get.find<ApiController>().changeInternetCheckerState(true);

//       // try {
//       response = await dio.get(apiUrl, queryParameters: queryData);
//       print("Raw Response Data: ${response.data}");
//       print("Response Type: ${response.data.runtimeType}");

//       if (response.statusCode == 200) {
//         executionMethod(context, true, response.data);
//         return;
//       }

//       executionMethod(context, false, response.data);
//       // } on dio_instance.DioError catch (e) {
//       //   executionMethod(context, false, e.response!.data);

//       //   if (e.response != null) {
//       //   } else {}
//       // }
//     }
//   } on SocketException catch (_) {
//     // Get.find<GeneralController>().updateFormLoaderController(false);
//     showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (BuildContext context) {
//           return CustomDialogBox(
//             title: "Please Try Again",
//             titleColor: AppColors.customDialogErrorColor,
//             descriptions: 'Internet Not Connected!',
//             text: "Ok",
//             functionCall: () {
//               Navigator.pop(context);
//             },
//             icon: Icons.view_array_sharp,
//           );
//         });
//     // Get.find<ApiController>().changeInternetCheckerState(false);
//   }
// }


import 'dart:convert'; // For JSON decoding
import 'dart:io'; // For InternetAddress
import 'package:dio/dio.dart' as dio_instance; // For HTTP requests
import 'package:flutter/material.dart'; // For UI components
import 'package:fuodz/consulting/config/app_colors.dart'; // Custom app colors
import 'package:fuodz/consulting/widgets/custom_dialog.dart'; // Custom dialog widget
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;

Future<void> getMethod(
  BuildContext context,
  String apiUrl,
  dynamic queryData,
  bool addAuthHeader,
  Function executionMethod,
) async {
  dio_instance.Response response;
  dio_instance.Dio dio = dio_instance.Dio();

  dio.options.headers.addAll(await ownServerAuth(apiUrl));
  // Set headers if authentication is required
  if (addAuthHeader) {
    // Uncomment and adjust this based on your storage/controller implementation
    // dio.options.headers['Authorization'] =
    //     'Bearer ${Get.find<GeneralController>().storageBox.read('authToken')}';
    // dio.options.headers['logged-in-as'] = 'customer';
  }

  try {
    // Check Internet connection
    final result = await InternetAddress.lookup('google.com');
    if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
      // Perform GET request
      response = await dio.get(apiUrl, queryParameters: queryData);

      // Debugging logs for response
      print("Raw Response Data: ${response.data}");
      print("Response Type: ${response.data.runtimeType}");

      // Handle successful response
      if (response.statusCode == 200) {
        final data = response.data is String
            ? jsonDecode(response.data) // Parse JSON string to a Map
            : response.data; // Already parsed as Map
        executionMethod(context, true, data);
        return;
      }

      // Handle non-200 status codes
      executionMethod(context, false, response.data);
    }
  } on SocketException catch (_) {
    // Handle no Internet connection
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
          icon: Icons.wifi_off,
        );
      },
    );
  } on dio_instance.DioError catch (e) {
    // Handle Dio-specific errors
    print("Dio Error: ${e.response?.data}");
    print("Dio Status Code: ${e.response?.statusCode}");

    // Pass error details to the execution method
    executionMethod(context, false, e.response?.data ?? 'Unknown Error');
  } catch (e) {
    // Handle unexpected errors
    print("Unexpected Error: $e");
    executionMethod(context, false, 'An unexpected error occurred.');
  }
}
