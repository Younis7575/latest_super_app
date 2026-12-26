import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import 'package:get/get.dart';
import 'package:fuodz/consulting/api_services/post_service.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../repositories/appointment_status_update_repo.dart';
import '../routes.dart';
import '../../widgets/appbar_widget.dart';
import '../../widgets/button_widget.dart';

class AppointmentDetailScreen extends StatefulWidget {
  const AppointmentDetailScreen({super.key});

  @override
  State<AppointmentDetailScreen> createState() =>
      AppointmentDetailScreenState();
}

class AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  // @override
  // void initState() {
  //   Get.find<GeneralController>()
  //               .selectedAppointmentHistoryLawyerForView
  //               .appointmentStatusCode ==
  //           2
  //       ? getMethod(
  //           context,
  //           "$getAgoraTokenUrl?channel=${Get.find<GeneralController>().channelForCall}",
  //           null,
  //           true,
  //           getAgoraTokenRepo)
  //       : null;
  // super.initState();
  // }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return ModalProgressHUD(
        progressIndicator: const CircularProgressIndicator(
          color: AppColors.primaryColor,
        ),
        inAsyncCall: generalController.appointmentStatusLoaderController,
        child: Scaffold(
          backgroundColor: AppColors.page,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: AppBarWidget(
              richTextSpan: const TextSpan(
                text: 'Appointment Detail',
                style: AppTextStyles.appbarTextStyle2,
                children: <TextSpan>[],
              ),
              leadingIcon: Icons.arrow_left,
              leadingOnTap: () {
                Get.back();
              },
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientOne,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    generalController.selectedAppointmentHistoryLawyerForView
                                .customerImage ==
                            null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: Image.asset(
                              scale: 4.h,
                              'assets/images/lawyer-image.png',
                              fit: BoxFit.cover,
                              height: 110.h,
                              width: 120.w,
                            ))
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: Image.network(
                              scale: 4.h,
                              mediaLink(generalController.selectedAppointmentHistoryLawyerForView.customerImage!),
                              fit: BoxFit.cover,
                              height: 110.h,
                              width: 120.w,
                            )),
                    SizedBox(width: 12.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          // "Client Name",
                          generalController
                              .selectedAppointmentHistoryLawyerForView.customerName!,
                          style: AppTextStyles.bodyTextStyle5,
                        ),
                        SizedBox(height: 16.h),
                        // const Text(
                        //   "Education Law",
                        //   style: AppTextStyles.bodyTextStyle13,
                        // ),
                        // SizedBox(height: 10.h),
                        Container(
                          padding: EdgeInsets.fromLTRB(10.w, 3.h, 10.w, 3.h),
                          decoration: BoxDecoration(
                              color: generalController
                                          .selectedAppointmentHistoryLawyerForView
                                          .appointmentStatusCode! ==
                                      1
                                  ? AppColors.primaryColor
                                  : generalController
                                              .selectedAppointmentHistoryLawyerForView
                                              .appointmentStatusCode! ==
                                          5
                                      ? AppColors.green.withOpacity(0.5)
                                      : generalController
                                                  .selectedAppointmentHistoryLawyerForView
                                                  .appointmentStatusCode! ==
                                              2
                                          ? AppColors.orange.withOpacity(0.5)
                                          : AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(5)),
                          child: Text(
                            // "Pending",
                            generalController.selectedAppointmentHistoryLawyerForView
                                .appointmentStatusName!,
                            style: AppTextStyles.bodyTextStyle13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 18.h),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                decoration: BoxDecoration(
                    color: AppColors.offWhite,
                    borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Appointment type",
                      style: AppTextStyles.bodyTextStyle10,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      generalController.selectedAppointmentHistoryLawyerForView
                          .appointmentTypeName!,
                      style: AppTextStyles.bodyTextStyle11,
                    ),
                    SizedBox(height: 16.h),
                    const Text(
                      "Date & Time",
                      style: AppTextStyles.bodyTextStyle10,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      "${generalController.selectedAppointmentHistoryLawyerForView.date!}${generalController.selectedAppointmentHistoryLawyerForView.startTime?.isNotEmpty != true ? '' : ' - ${generalController.selectedAppointmentHistoryLawyerForView.startTime}'}",
                      style: AppTextStyles.bodyTextStyle11,
                    ),
                    SizedBox(height: 16.h),
                    const Text(
                      "Fee",
                      style: AppTextStyles.bodyTextStyle10,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      "${generalController.selectedAppointmentHistoryLawyerForView.fee ?? 0}",
                      style: AppTextStyles.bodyTextStyle11,
                    ),
                    SizedBox(height: 16.h),
                    const Text(
                      "Questions",
                      style: AppTextStyles.bodyTextStyle10,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      generalController
                          .selectedAppointmentHistoryLawyerForView.question ?? '',
                      style: AppTextStyles.bodyTextStyle11,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              generalController.selectedAppointmentHistoryLawyerForView
                          .appointmentStatusCode ==
                      2
                  ? generalController.selectedAppointmentHistoryLawyerForView
                              .appointmentTypeId ==
                          1
                      ? ButtonWidgetOne(
                          onTap: () {
                            generalController.updateTokenForCall(
                                generalController.tokenForCall);
                            Get.snackbar("Consulting", "Video call in the app is not ready yet. Please use the contact details.", colorText: Colors.white, backgroundColor: Colors.black87);
                          },
                          buttonText: generalController
                              .selectedAppointmentHistoryLawyerForView
                              .appointmentTypeName!,
                          buttonTextStyle: AppTextStyles.bodyTextStyle8,
                          borderRadius: 10,
                          buttonColor: AppColors.primaryColor)
                      : generalController.selectedAppointmentHistoryLawyerForView
                                  .appointmentTypeId ==
                              2
                          ? ButtonWidgetOne(
                              onTap: () {
                                generalController.updateTokenForCall(
                                    generalController.tokenForCall);
                                Get.snackbar("Consulting", "Audio call in the app is not ready yet. Please use the contact details.", colorText: Colors.white, backgroundColor: Colors.black87);
                              },
                              buttonText: generalController
                                  .selectedAppointmentHistoryLawyerForView
                                  .appointmentTypeName!,
                              buttonTextStyle: AppTextStyles.bodyTextStyle8,
                              borderRadius: 10,
                              buttonColor: AppColors.primaryColor)
                          : generalController.selectedAppointmentHistoryLawyerForView
                                      .appointmentTypeId ==
                                  3
                              ? ButtonWidgetOne(
                                  onTap: () {
                                    generalController.updateTokenForCall(
                                        generalController.tokenForCall);
                                    Get.snackbar("Consulting", "Chat in the app is not ready yet. Please use the contact details.", colorText: Colors.white, backgroundColor: Colors.black87);
                                  },
                                  buttonText: generalController
                                      .selectedAppointmentHistoryLawyerForView
                                      .appointmentTypeName!,
                                  buttonTextStyle: AppTextStyles.bodyTextStyle8,
                                  borderRadius: 10,
                                  buttonColor: AppColors.primaryColor)
                              : Container()
                  : generalController.selectedAppointmentHistoryLawyerForView
                              .appointmentStatusCode !=
                          1
                      ? const SizedBox()
                      : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: ButtonWidgetOne(
                            onTap: () {
                              Get.find<GeneralController>()
                                  .updateAppointmentStatusLoaderController(
                                      true);
                              postMethod(
                                  context,
                                  "$updateAppointmentStatusCodeURL${generalController.selectedAppointmentHistoryLawyerForView.id}",
                                  {"appointment_status_code": 2},
                                  true,
                                  appointmentStatusUpdateRepo);
                            },
                            buttonText: "Accept",
                            buttonTextStyle: AppTextStyles.bodyTextStyle8,
                            borderRadius: 10,
                            buttonColor: AppColors.primaryColor)),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: ButtonWidgetOne(
                            onTap: () {
                              Get.find<GeneralController>()
                                  .updateAppointmentStatusLoaderController(
                                      true);
                              postMethod(
                                  context,
                                  "$updateAppointmentStatusCodeURL${generalController.selectedAppointmentHistoryLawyerForView.id}",
                                  {"appointment_status_code": 3},
                                  true,
                                  appointmentStatusUpdateRepo);
                            },
                            buttonText: "Reject",
                            buttonTextStyle: AppTextStyles.bodyTextStyle8,
                            borderRadius: 10,
                            buttonColor: AppColors.primaryColor)),
                      ],
                    )
            ]),
          ),
        ),
      );
    });
  }
}
