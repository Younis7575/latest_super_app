import 'package:flutter/material.dart';
import 'package:fuodz/consulting/models/lawyer_model.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import 'package:get/get.dart';
import '../../config/app_colors.dart';
import '../../widgets/custom_dialog.dart';

loggedInUserRepo(
    BuildContext context, bool responseCheck, Map<String, dynamic> response) {
  if (responseCheck) {
    final c = Get.find<GeneralController>();
    c.currentLawyerModel =
        GetLoggedInLawyerDataModel.fromJson(response['data']);
    c.update();
  } else {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return CustomDialogBox(
            title: "Please Try Again",
            titleColor: AppColors.customDialogErrorColor,
            descriptions: '${response["message"]}',
            text: "Ok",
            functionCall: () {
              Navigator.pop(context);
            },
            icon: Icons.error_outline,
          );
        });
  }
}
