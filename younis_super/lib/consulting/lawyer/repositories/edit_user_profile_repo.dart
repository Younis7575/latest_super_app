import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:dio/dio.dart' as dio_instance;
import '../../api_services/get_service.dart';
import '../../api_services/header.dart';
import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';

import '../../widgets/custom_dialog.dart';

import 'logged_in_user_repo.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;

editUserProfileDataRepo(
    BuildContext context, bool responseCheck, Map<String, dynamic> response) {
  if (responseCheck) {
    if (response['success'].toString() == 'true') {
      print("${response['data']} Response Data 1");
      // Get.find<EditUserProfileController>().update();
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return CustomDialogBox(
              title: 'Success!',
              titleColor: AppColors.customDialogSuccessColor,
              descriptions: "Profile Updated Successfully",
              text: "Ok",
              functionCall: () {
                Navigator.pop(context);
                Get.back();
              },
             icon: Icons.check_circle,
            );
          });
      Get.find<GeneralController>().updateFormLoaderController(false);
    } else {
      print("$response False Response");
      showDialog(
          context: Get.context!,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return CustomDialogBox(
              title: "Failed",
              titleColor: AppColors.customDialogErrorColor,
              descriptions: '${response["message"] ?? "The profile could not be saved."}',
              text: 'Ok',
              functionCall: () {
                Navigator.pop(context);
              },
              icon: Icons.error_outline,
            );
          });
      Get.find<GeneralController>().updateFormLoaderController(false);
    }
  } else if (!responseCheck) {
    showDialog(
        context: Get.context!,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return CustomDialogBox(
            title: "Failed",
            titleColor: AppColors.customDialogErrorColor,
            descriptions: '${response["message"] ?? "The profile could not be saved."}',
            text: "Ok",
            functionCall: () {
              Navigator.pop(context);
            },
            icon: Icons.error_outline,
          );
        });
    Get.find<GeneralController>().updateFormLoaderController(false);
  }
}

editUserProfileImageRepo(
  String? firstName,
  String? lastName,
  String? userName,
  String? description,
  String? addressLine1,
  String? addressLine2,
  // int? cityId,
  // int? countryId,
  // int? stateId,
  String? zipCode,
  dynamic lawyerCategories,
  dynamic languages,
  dynamic tags,
  File? file1,
  File? file2,
) async {
  dio_instance.FormData formData =
      dio_instance.FormData.fromMap(<String, dynamic>{
    "logged-in-as": "lawyer",
    'first_name': firstName,
    'last_name': lastName,
    "user_name": userName,
    "description": description,
    "address_line_1": addressLine1,
    "address_line_2": addressLine2,
    // "city_id": cityId,
    // "country_id": countryId,
    // "state_id": stateId,
    "zip_code": zipCode,
    "lawyer_categories": lawyerCategories,
    "languages": languages,
    "tags": tags,
    'image': await dio_instance.MultipartFile.fromFile(
      file1!.path,
    ),
    'icon': await dio_instance.MultipartFile.fromFile(
      file2!.path,
    )
  });
  dio_instance.Dio dio = dio_instance.Dio();

  setCustomHeader(dio, 'logged-in-as', 'lawyer');
  dio.options.headers.addAll(await ownServerAuth(editUserProfileURL));

  dio_instance.Response response;

  try {
    response = await dio.post(editUserProfileURL, data: formData);
    log("${response} Image Repo Response");

    if (response.statusCode == 200) {
      log("${response}Image Repo Response 2");
      if (response.data['success'].toString() == 'true') {
        getMethod(Get.context!, getLoggedInUserUrl, {'login_as': "lawyer"},
            true, loggedInUserRepo);
        // Get.find<GeneralController>().currentLawyerModel =
        //     GetLoggedInLawyerDataModel.fromJson(response.data['data']);
        // Get.find<GeneralController>().storageBox.write('userData',
        //     jsonEncode(Get.find<GeneralController>().currentLawyerModel));
        log("${response.data['data']}Image Repo Response 3");
        showDialog(
            context: Get.context!,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return CustomDialogBox(
                title: 'Succes',
                titleColor: AppColors.customDialogSuccessColor,
                descriptions: 'Profile Updated Successfully',
                text: 'Ok',
                functionCall: () {
                  Navigator.pop(context);
                  Get.back();
                },
                icon: Icons.check_circle,
              );
            });
        Get.find<GeneralController>().updateFormLoaderController(false);
      } else {
        showDialog(
            context: Get.context!,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return CustomDialogBox(
                title: 'Failed',
                titleColor: AppColors.customDialogErrorColor,
                descriptions: 'The profile could not be saved. Please check the fields and the picture.',
                text: 'Ok',
                functionCall: () {
                  Navigator.pop(context);
                },
                icon: Icons.error_outline,
              );
            });
        Get.find<GeneralController>().updateFormLoaderController(false);
      }
    } else {
      Get.find<GeneralController>().updateFormLoaderController(false);
      showDialog(
          context: Get.context!,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return CustomDialogBox(
              title: 'Failed',
              titleColor: AppColors.customDialogErrorColor,
              descriptions: 'The profile could not be saved. Please check the fields and the picture.',
              text: 'Ok',
              functionCall: () {
                Navigator.pop(context);
              },
              icon: Icons.error_outline,
            );
          });
    }
  } on dio_instance.DioError catch (e) {
    log("${e} Image Cath Response");
    Get.find<GeneralController>().updateFormLoaderController(false);
    showDialog(
        context: Get.context!,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return CustomDialogBox(
            title: 'Failed',
            titleColor: AppColors.customDialogErrorColor,
            descriptions: 'The profile could not be saved. Please check the fields and the picture.',
            text: 'Ok',
            functionCall: () {
              Navigator.pop(context);
            },
            icon: Icons.error_outline,
          );
        });
    log('Exception..${e.response}');
  }
}
