import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/app_colors.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';

import '../../widgets/custom_dialog.dart';

signUpWithEmailRepo(
    BuildContext context, bool responseCheck, Map<String, dynamic> response) {
  // Get.find<GeneralController>().genericResponseModel =
  //     GetResponseModel.fromJson(response);
  if (responseCheck) {
    Get.find<GeneralController>().updateFormLoaderController(false);

    if (response['success'].toString() == 'true') {
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return CustomDialogBox(
              title: 'Signup Successfully',
              titleColor: AppColors.customDialogSuccessColor,
              descriptions: "Let's Login",
              text: "Ok",
              functionCall: () {
                Navigator.pop(context);
                Get.back();
              },
              icon: Icons.check_circle,
            );
          });
    } else {
      if (response['errors'].containsKey('email')) {
        Get.snackbar('Error', 'Email already exist', colorText: Colors.white, backgroundColor: Colors.black87);
        // Get.find<SignUpController>().emailValidator =
        //     response['errors']['email'][0];
        // Get.find<SignUpController>().update();
      }
    }
  } else if (!responseCheck) {
    Get.find<GeneralController>().updateFormLoaderController(false);
    // log("${Get.find<GeneralController>().genericResponseModel.toJson().toString()}");
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return CustomDialogBox(
            title: response['message'].toString(),
            titleColor: AppColors.customDialogErrorColor,
            descriptions: 'Please Try Again!',
            text: "Ok",
            functionCall: () {
              Navigator.pop(context);
            },
            icon: Icons.error_outline,
          );
        });
  }
}
