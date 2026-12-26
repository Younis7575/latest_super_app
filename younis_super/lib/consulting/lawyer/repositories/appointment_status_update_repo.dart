import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/consulting/lawyer/routes.dart';
import '../../config/app_colors.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../../widgets/custom_dialog.dart';
import '../../api_services/get_service.dart';
import '../../api_services/urls.dart';
import 'lawyer_appointment_history_repo.dart';

appointmentStatusUpdateRepo(
    BuildContext context, bool responseCheck, Map<String, dynamic> response) {
  if (responseCheck) {
    if (response["success"] == true) {
      Get.find<GeneralController>()
          .updateAppointmentStatusLoaderController(false);
      Get.back();
      // The lists show the new status.
      getMethod(Get.context!, "$getLawyerAppointmentHistory?page=1", null, true,
          getAllLawyerAppointmentHistoryRepo);
    }
  } else {
    Get.find<GeneralController>()
        .updateAppointmentStatusLoaderController(false);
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
