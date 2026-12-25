
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import 'package:fuodz/consulting/models/customer_appointment_history_model.dart';
import 'package:fuodz/betting/app/components/extension.dart';

import '../../api_services/get_service.dart';
import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../controllers/customer_appointment_history_controller.dart';
import 'appointment_detail_screen.dart';
import '../controllers/general_controller.dart';
import '../repositories/customer_appointment_history_repo.dart';
import '../../widgets/appbar_widget.dart';

class AppointmentHistoryScreen extends StatefulWidget {
  const AppointmentHistoryScreen({super.key});

  @override
  State<AppointmentHistoryScreen> createState() =>
      _AppointmentHistoryScreenState();
}

class _AppointmentHistoryScreenState extends State<AppointmentHistoryScreen> {
  final logic = Get.put(CustomerAppointmentHistoryController());

  List<CustomerAppointmentHistoryModel>? pendingList = [];
  String? fromBookAppointment = Get.parameters["fromBookAppointment"];

  @override
  void initState() {
    super.initState();
    getMethod(context, "$getCustomerAppointmentHistory?page=1", null, true,
        getAllCustomerAppointmentHistoryRepo);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CustomerAppointmentHistoryController>(
        builder: (customerAppointmentHistoryController) {
      return DefaultTabController(
        length: 4, // length of tabs
        initialIndex: 0,
        child: Scaffold(
          backgroundColor: PaintColor.bgColor,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: AppBarWidget(
              richTextSpan: const TextSpan(
                text: 'Appointment History',
                style: AppTextStyles.appbarTextStyle2,
                children: <TextSpan>[],
              ),
              leadingIcon: Icons.arrow_left,
              leadingOnTap: () {
                Get.back();
              },
            ),
          ),
          body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Theme(
                  data: ThemeData()
                      .copyWith(dividerColor: AppColors.primaryColor),
                  child: TabBar(
                    labelColor: AppColors.white,
                    unselectedLabelColor: Colors.white60,
                    // dividerColor: AppColors.primaryColor,
                    padding: const EdgeInsets.fromLTRB(3, 6, 3, 6),
                    indicatorPadding: const EdgeInsets.fromLTRB(3, 4, 3, 4),
                    labelPadding: EdgeInsets.zero,
                    labelStyle: AppTextStyles.buttonTextStyle2,
                    unselectedLabelStyle: AppTextStyles.buttonTextStyle7,
                    indicatorSize: TabBarIndicatorSize.tab,
                    
                    // indicator: TabBarIndicatorSize.
              
                    tabs: const [
                      Tab(text: 'All'),
                      Tab(text: 'Pending'),
                      Tab(text: 'Accepted'),
                      Tab(text: 'Completed'),
                    ],
                  ),
                ),
                !customerAppointmentHistoryController
                        .allCustomerAppointmentHistoryLoader
                    ? Expanded(child: Loader())
                    : Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                              border: Border(
                                  top: BorderSide(
                                      color: AppColors.primaryColor,
                                      width: 1))),
                          child: TabBarView(children: <Widget>[
                            // All Appointment History
                            ListView.builder(
                              scrollDirection: Axis.vertical,
                              shrinkWrap: true,
                              itemCount: customerAppointmentHistoryController
                                  .customerAllAppointmentHistoryListForPagination
                                  .length,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(top: 18),
                              itemBuilder: (context, index) {
                                return Container(
                                  padding:
                                      const EdgeInsets.fromLTRB(18, 0, 18, 18),
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.fromLTRB(
                                            12, 12, 12, 12),
                                        // margin: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                                        decoration: const BoxDecoration(
                                          color: AppColors.offWhite,
                                          borderRadius: BorderRadius.only(
                                            topRight: Radius.circular(10),
                                            topLeft: Radius.circular(10),
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Row(
                                              children: [
                                                // ClipRRect(
                                                //   borderRadius:
                                                //       BorderRadius.circular(
                                                //           10),
                                                //   child: const Image(
                                                //     image: AssetImage(
                                                //         'assets/images/lawyer-image.png'),
                                                //   ),
                                                // ),
                                                customerAppointmentHistoryController
                                                            .customerAllAppointmentHistoryListForPagination[
                                                                index]
                                                            .lawyerImage ==
                                                        null
                                                    ? ClipRRect(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8.r),
                                                        child: Image.asset(
                                                          scale: 4.h,
                                                          'assets/images/lawyer-image.png',
                                                          fit: BoxFit.cover,
                                                          height: 110.h,
                                                          width: 120.0,
                                                        ))
                                                    : ClipRRect(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8.r),
                                                        child: Image.network(
                                                          scale: 4.h,
                                                          '$mediaUrl${customerAppointmentHistoryController.customerAllAppointmentHistoryListForPagination[index].lawyerImage!}',
                                                          fit: BoxFit.cover,
                                                          height: 110.h,
                                                          width: 120.0,
                                                        ),
                                                      ),
                                                SizedBox(
                                                  width: 12.0,
                                                ),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Row(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Flexible(
                                                            child: Text(
                                                              // "Jhon Doe",
                                                              customerAppointmentHistoryController
                                                                  .customerAllAppointmentHistoryListForPagination[
                                                                      index]
                                                                  .lawyerName!,
                                                              textAlign:
                                                                  TextAlign
                                                                      .start,
                                                              style: AppTextStyles
                                                                  .bodyTextStyle10,
                                                            ),
                                                          ),
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .fromLTRB(
                                                                    5, 2, 5, 2),
                                                            decoration: BoxDecoration(
                                                                color: customerAppointmentHistoryController.customerAllAppointmentHistoryListForPagination[index].appointmentStatusCode! == 1
                                                                    ? AppColors.primaryColor
                                                                    : customerAppointmentHistoryController.customerAllAppointmentHistoryListForPagination[index].appointmentStatusCode! == 5
                                                                        ? AppColors.green.withOpacity(0.5)
                                                                        : customerAppointmentHistoryController.customerAllAppointmentHistoryListForPagination[index].appointmentStatusCode! == 2
                                                                            ? AppColors.orange.withOpacity(0.5)
                                                                            : AppColors.primaryColor,
                                                                borderRadius: BorderRadius.circular(5)),
                                                            child: Text(
                                                              // "Pending",
                                                              customerAppointmentHistoryController
                                                                  .customerAllAppointmentHistoryListForPagination[
                                                                      index]
                                                                  .appointmentStatusName!,
                                                              style: AppTextStyles
                                                                  .bodyTextStyle4,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(
                                                        height: 8,
                                                      ),
                                                      const Text(
                                                        "Education Law Specialist",
                                                        textAlign:
                                                            TextAlign.start,
                                                        style: AppTextStyles
                                                            .bodyTextStyle3,
                                                      ),
                                                      const SizedBox(
                                                        height: 8,
                                                      ),
                                                      const Text(
                                                        'LLB | Master of Dispute Resolution | Master of Legal Studies | Master of Laws',
                                                        textAlign:
                                                            TextAlign.start,
                                                        style: AppTextStyles
                                                            .bodyTextStyle3,
                                                      ),
                                                      const SizedBox(
                                                        height: 8,
                                                      ),
                                                      InkWell(
                                                        onTap: () {
                                                          Get.find<GeneralController>()
                                                              .updateSelectedAppointmentHistoryForView(
                                                                  customerAppointmentHistoryController
                                                                          .customerAllAppointmentHistoryListForPagination[
                                                                      index]);
                                                          Get.to(() => const AppointmentDetailScreen());

                                                        },
                                                        child: const Text(
                                                          'View Details',
                                                          textAlign:
                                                              TextAlign.start,
                                                          style: AppTextStyles
                                                              .bodyTextStyle1,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.fromLTRB(
                                            20, 8, 20, 8),
                                        decoration: const BoxDecoration(
                                            borderRadius: BorderRadius.only(
                                              bottomRight: Radius.circular(10),
                                              bottomLeft: Radius.circular(10),
                                            ),
                                            gradient: AppColors.gradientOne),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(Icons.date_range),
                                                SizedBox(width: 5.0),
                                                Text(
                                                  // "Mon, 28th March, 2023",
                                                  customerAppointmentHistoryController
                                                      .customerAllAppointmentHistoryListForPagination[
                                                          index]
                                                      .date!,
                                                  style: AppTextStyles
                                                      .bodyTextStyle6,
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Icon(Icons.timer),
                                                SizedBox(width: 5.0),
                                                Text(
                                                  customerAppointmentHistoryController
                                                          .customerAllAppointmentHistoryListForPagination[
                                                              index]
                                                          .startTime ??
                                                      "",
                                                  style: AppTextStyles
                                                      .bodyTextStyle6,
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                customerAppointmentHistoryController
                                                            .customerAllAppointmentHistoryListForPagination[
                                                                index]
                                                            .appointmentTypeId! ==
                                                        1
                                                    ? Icon(Icons.video_call)
                                                    : customerAppointmentHistoryController
                                                                .customerAllAppointmentHistoryListForPagination[
                                                                    index]
                                                                .appointmentTypeId! ==
                                                            2
                                                        ? Icon(Icons.volume_down_alt)
                                                        : customerAppointmentHistoryController
                                                                    .customerAllAppointmentHistoryListForPagination[
                                                                        index]
                                                                    .appointmentTypeId! ==
                                                                3
                                                            ?                               Icon(Icons.comment)

                                                            : Container(),
                                                SizedBox(width: 5.0),
                                                Text(
                                                  // "Video Call",
                                                  customerAppointmentHistoryController
                                                      .customerAllAppointmentHistoryListForPagination[
                                                          index]
                                                      .appointmentTypeName!,
                                                  style: AppTextStyles
                                                      .bodyTextStyle6,
                                                ),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            // Pending Appointment History
                            appointmentHistoryWidget(
                                1, customerAppointmentHistoryController),
                            // Accepted Appointment History
                            appointmentHistoryWidget(
                                2, customerAppointmentHistoryController),
                            // Completed Appointment History
                            appointmentHistoryWidget(
                                5, customerAppointmentHistoryController),
                          ]),
                        ),
                      )
              ]),
        ),
      );
    });
  }

  // Appointment History
  Widget appointmentHistoryWidget(
      int statusCode,
      CustomerAppointmentHistoryController
          customerAppointmentHistoryController) {
    return customerAppointmentHistoryController
            .customerAllAppointmentHistoryListForPagination
            .where((i) => i.appointmentStatusCode == statusCode)
            .toList()
            .isNotEmpty
        ? ListView.builder(
            scrollDirection: Axis.vertical,
            shrinkWrap: true,
            // ignore: iterable_contains_unrelated_type
            itemCount: customerAppointmentHistoryController
                .customerAllAppointmentHistoryListForPagination
                .where((i) => i.appointmentStatusCode == statusCode)
                .toList()
                .length,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 18),
            itemBuilder: (context, index) {
              return Container(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      // margin: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                      decoration: const BoxDecoration(
                        color: AppColors.offWhite,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(10),
                          topLeft: Radius.circular(10),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              // ClipRRect(
                              //   borderRadius:
                              //       BorderRadius.circular(
                              //           10),
                              //   child: const Image(
                              //     image: AssetImage(
                              //         'assets/images/lawyer-image.png'),
                              //   ),
                              // ),
                              customerAppointmentHistoryController
                                          .customerAllAppointmentHistoryListForPagination[
                                              index]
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
                                        '$mediaUrl${customerAppointmentHistoryController.customerAllAppointmentHistoryListForPagination[index].lawyerImage!}',
                                        fit: BoxFit.cover,
                                        height: 110.h,
                                        width: 120.0,
                                      ),
                                    ),
                              SizedBox(
                                width: 12.0,
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            // "Jhon Doe",
                                            customerAppointmentHistoryController
                                                .customerAllAppointmentHistoryListForPagination
                                                .where((i) =>
                                                    i.appointmentStatusCode ==
                                                    statusCode)
                                                .toList()[index]
                                                .lawyerName!,
                                            textAlign: TextAlign.start,
                                            style:
                                                AppTextStyles.bodyTextStyle10,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.fromLTRB(
                                              5, 2, 5, 2),
                                          decoration: BoxDecoration(
                                              color: customerAppointmentHistoryController
                                                          .customerAllAppointmentHistoryListForPagination
                                                          .where((i) =>
                                                              i.appointmentStatusCode ==
                                                              statusCode)
                                                          .toList()[index]
                                                          .appointmentStatusCode! ==
                                                      1
                                                  ? AppColors.primaryColor
                                                  : customerAppointmentHistoryController
                                                              .customerAllAppointmentHistoryListForPagination
                                                              .where((i) =>
                                                                  i.appointmentStatusCode ==
                                                                  statusCode)
                                                              .toList()[index]
                                                              .appointmentStatusCode! ==
                                                          5
                                                      ? AppColors.green
                                                          .withOpacity(0.5)
                                                      : customerAppointmentHistoryController
                                                                  .customerAllAppointmentHistoryListForPagination
                                                                  .where((i) =>
                                                                      i.appointmentStatusCode ==
                                                                      statusCode)
                                                                  .toList()[index]
                                                                  .appointmentStatusCode! ==
                                                              2
                                                          ? AppColors.orange.withOpacity(0.5)
                                                          : AppColors.primaryColor,
                                              borderRadius: BorderRadius.circular(5)),
                                          child: Text(
                                            // statusCode,
                                            customerAppointmentHistoryController
                                                .customerAllAppointmentHistoryListForPagination
                                                .where((i) =>
                                                    i.appointmentStatusCode ==
                                                    statusCode)
                                                .toList()[index]
                                                .appointmentStatusName!,
                                            style: AppTextStyles.bodyTextStyle4,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 24.h,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        Get.find<GeneralController>()
                                            .updateSelectedAppointmentHistoryForView(
                                                customerAppointmentHistoryController
                                                    .customerAllAppointmentHistoryListForPagination
                                                    .where((i) =>
                                                        i.appointmentStatusCode ==
                                                        statusCode)
                                                    .toList()[index]);
                                        Get.to(() => const AppointmentDetailScreen());

                                      },
                                      child: const Text(
                                        'View Details',
                                        textAlign: TextAlign.start,
                                        style: AppTextStyles.bodyTextStyle1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      decoration: const BoxDecoration(
                          borderRadius: BorderRadius.only(
                            bottomRight: Radius.circular(10),
                            bottomLeft: Radius.circular(10),
                          ),
                          gradient: AppColors.gradientOne),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.date_range),
                              SizedBox(width: 5.0),
                              Text(
                                // "Mon, 28th March, 2023",
                                customerAppointmentHistoryController
                                    .customerAllAppointmentHistoryListForPagination
                                    .where((i) =>
                                        i.appointmentStatusCode == statusCode)
                                    .toList()[index]
                                    .date!,
                                style: AppTextStyles.bodyTextStyle6,
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Icon(Icons.timer),
                              SizedBox(width: 5.0),
                              Text(
                                customerAppointmentHistoryController
                                        .customerAllAppointmentHistoryListForPagination[
                                            index]
                                        .startTime ??
                                    "",
                                style: AppTextStyles.bodyTextStyle6,
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              customerAppointmentHistoryController
                                          .customerAllAppointmentHistoryListForPagination
                                          .where((i) =>
                                              i.appointmentStatusCode ==
                                              statusCode)
                                          .toList()[index]
                                          .appointmentTypeId! ==
                                      1
                                  ? Icon(Icons.video_call)
                                  : customerAppointmentHistoryController
                                              .customerAllAppointmentHistoryListForPagination
                                              .where((i) =>
                                                  i.appointmentStatusCode ==
                                                  statusCode)
                                              .toList()[index]
                                              .appointmentTypeId! ==
                                          2
                                      ? Icon(Icons.volume_down_alt)
                                      : customerAppointmentHistoryController
                                                  .customerAllAppointmentHistoryListForPagination
                                                  .where((i) =>
                                                      i.appointmentStatusCode ==
                                                      statusCode)
                                                  .toList()[index]
                                                  .appointmentTypeId! ==
                                              3
                                          ?                               Icon(Icons.comment)

                                          : Container(),
                              SizedBox(width: 5.0),
                              Text(
                                // "Video Call",
                                customerAppointmentHistoryController
                                    .customerAllAppointmentHistoryListForPagination
                                    .where((i) =>
                                        i.appointmentStatusCode == statusCode)
                                    .toList()[index]
                                    .appointmentTypeName!,
                                style: AppTextStyles.bodyTextStyle6,
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          )
        : const Center(
            child: Text(
              "No Data Found",
              style: AppTextStyles.bodyTextStyle2,
            ),
          );
  }
}
