import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:fuodz/betting/app/components/extension.dart';

import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';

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
  @override
  void dispose() {
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: AppBarWidget(
            leadingIcon: Icons.arrow_left,
            leadingOnTap: () {
              Get.back();
            },
            richTextSpan: const TextSpan(
              text: 'Appointment Detail',
              style: AppTextStyles.appbarTextStyle2,
              children: <TextSpan>[],
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(16.0, 16.h, 16.0, 16.0),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientOne,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    generalController.selectedAppointmentHistoryForView
                                .lawyerImage ==
                            null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: Image.asset(
                              scale: 4.h,
                              'assets/images/lawyer-image.png',
                              fit: BoxFit.cover,
                              height: 110.h,
                              width: 120.0,
                            ))
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: Image.network(
                              scale: 4.h,
                              '$mediaUrl${generalController.selectedAppointmentHistoryForView.lawyerImage ?? ''}',
                              fit: BoxFit.cover,
                              height: 110.h,
                              width: 120.0,
                            ),
                          ),
                    Flexible(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.0, 0, 16.0, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              // "Lawyer Name",
                              generalController
                                  .selectedAppointmentHistoryForView
                                  .lawyerName ?? '',
                              style: AppTextStyles.bodyTextStyle5,
                            ),
                            SizedBox(height: 16.0),
                            Container(
                              padding:
                                  EdgeInsets.fromLTRB(10.0, 4.h, 10.0, 4.0),
                              decoration: BoxDecoration(
                                  color: generalController
                                              .selectedAppointmentHistoryForView
                                              .appointmentStatusCode! ==
                                          1
                                      ? AppColors.primaryColor
                                      : generalController
                                                  .selectedAppointmentHistoryForView
                                                  .appointmentStatusCode! ==
                                              5
                                          ? AppColors.green.withOpacity(0.5)
                                          : generalController
                                                      .selectedAppointmentHistoryForView
                                                      .appointmentStatusCode! ==
                                                  2
                                              ? AppColors.orange
                                                  .withOpacity(0.5)
                                              : AppColors.primaryColor,
                                  borderRadius: BorderRadius.circular(0)),
                              child: Text(
                                // "Pending",
                                generalController
                                    .selectedAppointmentHistoryForView
                                    .appointmentStatusName ?? '',
                                style: AppTextStyles.bodyTextStyle13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 18.0),
              Container(
                padding: EdgeInsets.fromLTRB(14.0, 17.h, 14.0, 17.0),
                margin: EdgeInsets.only(bottom: 18.0),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.offWhite,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Appointment Type",
                      style: AppTextStyles.headingTextStyle5,
                    ),
                    SizedBox(height: 6.0),
                    Text(
                      // "Appointment Type",
                      generalController.selectedAppointmentHistoryForView
                          .appointmentTypeName ?? '',
                      style: AppTextStyles.bodyTextStyle7,
                    ),
                    SizedBox(height: 18.0),
                    Text(
                      "Date & Time",
                      style: AppTextStyles.headingTextStyle5,
                    ),
                    SizedBox(height: 6.0),
                    Text(
                      "${generalController.selectedAppointmentHistoryForView.date ?? ''} | ${generalController.selectedAppointmentHistoryForView.startTime ?? ""}",
                      style: AppTextStyles.bodyTextStyle7,
                    ),
                    SizedBox(height: 18.0),
                    Text(
                      "Questions",
                      style: AppTextStyles.headingTextStyle5,
                    ),
                    SizedBox(height: 6.0),
                    Text(
                      generalController
                          .selectedAppointmentHistoryForView.question ?? '',
                      style: AppTextStyles.bodyTextStyle7,
                    ),
                  ],
                ),
              ),
              // SizedBox(height: 18.0),
              Container(
                padding: EdgeInsets.fromLTRB(14.0, 17.h, 14.0, 17.0),
                margin: EdgeInsets.only(bottom: 18.0),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.offWhite,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Attachments",
                      style: AppTextStyles.headingTextStyle5,
                    ),
                    SizedBox(height: 6.0),
                    Text(
                      "",
                      // generalController
                      //     .selectedAppointmentHistoryForView.attachmentUrl!
                      //     .toString(),
                      style: AppTextStyles.bodyTextStyle7,
                    ),
                  ],
                ),
              ),

              generalController.selectedAppointmentHistoryForView
                              .appointmentStatusCode ==
                          2 &&
                      generalController.selectedAppointmentHistoryForView
                              .appointmentTypeId ==
                          3
                  ? ButtonWidgetOne(
                      onTap: () {
                        Get.snackbar("Consulting", "Chat in the app is not ready yet. Please use the contact details.", colorText: Colors.white, backgroundColor: Colors.black87);
                      },
                      buttonText: "Chat Now",
                      buttonTextStyle: AppTextStyles.bodyTextStyle8,
                      borderRadius: 10,
                      buttonColor: AppColors.primaryColor)
                  : Container(),
            ],
          ),
        ),
      );
    });
  }
}
