import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/user/screens/chat_appointment_screen.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../api_services/get_service.dart';
import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../controllers/lawyer_appointment_types_controller.dart';
import '../controllers/lawyer_book_appointment_controller.dart';
import '../repositories/lawyer_appointment_types_repo.dart';
import '../../widgets/appbar_widget.dart';
import '../../widgets/lawyer_broadcasts_list_widget.dart';
import '../../widgets/lawyer_podcasts_list_widget.dart';
import '../../widgets/lawyer_reviews_list_widget.dart';

class LawyerUserProfileScreen extends StatefulWidget {
  LawyerUserProfileScreen();

  @override
  State<LawyerUserProfileScreen> createState() =>
      _LawyerUserProfileScreenState();
}

class _LawyerUserProfileScreenState extends State<LawyerUserProfileScreen> {
  final lawyerBookAppointmentlogic =
      Get.put(LawyerAppointmentScheduleController());
  final lawyerAppointmentTypeslogic =
      Get.put(LawyerAppointmentTypesController());
  @override
  void initState() {
    super.initState();
    print(
        "${Get.find<GeneralController>().selectedLawyerForView.userName} LawyerUsername");
    getMethod(
        context,
        '$getLawyerAppointmentTypes${Get.find<GeneralController>().selectedLawyerForView.userName}/appointment_types',
        null,
        false,
        getLawyerAppointmentTypesRepo);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<LawyerAppointmentTypesController>(
          builder: (lawyerAppointmentTypesController) {
        return Scaffold(
          backgroundColor: PaintColor.bgColor,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: AppBarWidget(
              richTextSpan: TextSpan(
                
                text: 'Lawyer Profile',
                style: TextStyle(
                    color:PaintColor.textColor,fontSize: 12),
                children: <TextSpan>[],
              ),
              leadingIcon: Icons.arrow_left,
              leadingOnTap: () {
                Get.back();
              },
            ),
          ),
          body: !lawyerAppointmentTypesController.lawyerAppointmentTypesLoader
              ? Center(
                  child: CircularProgressIndicator(),
                )
              : SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: CutCard(
                          painter: RectangleCard(),
                          child: Padding(
                            padding: const EdgeInsets.all(50),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const SizedBox(
                                      width: 12,
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                              // "Jhon Doe",
                                              generalController
                                                  .selectedLawyerForView.name
                                                  .toString(),
                                              textAlign: TextAlign.start,
                                              style: TextStyle(
                                                  color:PaintColor.textColor,
                                                      )),
                                          const SizedBox(
                                            height: 4,
                                          ),
                                          SizedBox(
                                            height: 20,
                                            width: 170.0,
                                            child: ListView(
                                              shrinkWrap: true,
                                              scrollDirection: Axis.horizontal,
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              children: List.generate(
                                                  generalController
                                                      .selectedLawyerForView
                                                      .lawyerCategories!
                                                      .length, (index1) {
                                                return Text(
                                                    "${generalController.selectedLawyerForView.lawyerCategories![index1].name} | ",
                                                    textAlign: TextAlign.start,
                                                    style: TextStyle(
                                                        color: PaintColor.textColor,
                                                            ));
                                              }),
                                            ),
                                          ),
                                          SizedBox(
                                            height: 8.h,
                                          ),
                                          Row(
                                            children: [
                                              RatingBar.builder(
                                                initialRating: generalController
                                                    .selectedLawyerForView
                                                    .rating!
                                                    .toDouble(),
                                                minRating: 1,
                                                itemSize: 15.h,
                                                direction: Axis.horizontal,
                                                allowHalfRating: true,
                                                itemCount: 5,
                                                ignoreGestures: true,
                                                itemPadding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 0.0),
                                                itemBuilder: (context, _) =>
                                                    const Icon(
                                                  Icons.star,
                                                  color: Colors.amber,
                                                ),
                                                onRatingUpdate:
                                                    (double value) {},
                                              ),
                                              SizedBox(width: 5.0),
                                              Text(
                                                  // '4.5',
                                                  "(${generalController.selectedLawyerForView.rating!})",
                                                  textAlign: TextAlign.start,
                                                  style: TextStyle(
                                                      color: PaintColor.textColor,
                                                          )),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 8,
                                          ),
                                          Text(
                                              "${generalController.selectedLawyerForView.userName}",
                                              textAlign: TextAlign.start,
                                              style: TextStyle(
                                                  color: PaintColor.textColor,
                                                      )),
                                          const SizedBox(
                                            height: 8,
                                          ),
                                          Row(
                                            children: [
                                              GestureDetector(
                                                onTap: () async {
                                                  await launchUrl(Uri.parse(
                                                      "${generalController.selectedLawyerForView.lawyerSettings!.facebookUrl}"));
                                                },
                                                child: Icon(Icons.facebook,color: PaintColor.iconColor2,),
                                              ),
                                              SizedBox(
                                                width: 10.0,
                                              ),
                                              GestureDetector(
                                                onTap: () async {
                                                  await launchUrl(Uri.parse(
                                                      "${generalController.selectedLawyerForView.lawyerSettings!.instagramUrl}"));
                                                },
                                                child: Image.asset(
                                                    "assets/icons/🦆 icon _Instagram_.png"),
                                              ),
                                              SizedBox(
                                                width: 10.0,
                                              ),
                                              GestureDetector(
                                                onTap: () async {
                                                  await launchUrl(Uri.parse(
                                                      "${generalController.selectedLawyerForView.lawyerSettings!.twitterUrl}"));
                                                },
                                                child: Image.asset(
                                                  "assets/icons/x.png",
                                                  width: 20,
                                                  height: 20,
                                                ),
                                              ),
                                              SizedBox(
                                                width: 20,
                                              ),
                                              Container(
                                                width: 100,
                                                height: 25,
                                                child: SuperButton(
                                                  title: 'Book',
                                                  onPressed: () {
                                                    Get.put(
                                                        LawyerAppointmentScheduleController());
                                                    Get.to(() =>
                                                        ChatAppointmentScreen());
                                                  },
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 18,
                                ),
                                SizedBox(
                                  height: 32.h,
                                  child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount:
                                          lawyerAppointmentTypesController
                                              .getLawyerAppointmentTypesModel
                                              .data!
                                              .length,
                                      scrollDirection: Axis.horizontal,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemBuilder:
                                          (BuildContext context, int index) {
                                        return InkWell(
                                          onTap: () {},
                                          child: const SizedBox(width: 1),
                                          // child: Row(
                                          //   children: [
                                          //     ButtonWidgetTwo(
                                          //       borderRadius: 5,
                                          //       buttonColor: AppColors.gradientTwo,
                                          //       buttonIcon: lawyerAppointmentTypesController
                                          //                   .getLawyerAppointmentTypesModel
                                          //                   .data![index]
                                          //                   .id ==
                                          //               1
                                          //           ? 'assets/icons/🦆 icon _Video_.png'
                                          //           : lawyerAppointmentTypesController
                                          //                       .getLawyerAppointmentTypesModel
                                          //                       .data![index]
                                          //                       .id ==
                                          //                   2
                                          //               ? 'assets/icons/🦆 icon _Volume Up_.png'
                                          //               : lawyerAppointmentTypesController
                                          //                           .getLawyerAppointmentTypesModel
                                          //                           .data![index]
                                          //                           .id ==
                                          //                       3
                                          //                   ? 'assets/icons/🦆 icon _comments_.png'
                                          //                   : '',
                                          //       buttonText:
                                          //           lawyerAppointmentTypesController
                                          //               .getLawyerAppointmentTypesModel
                                          //               .data![index]
                                          //               .displayName
                                          //               .toString(),
                                          //       buttonTextStyle:
                                          //           AppTextStyles.buttonTextStyle6,
                                          //       iconHeight: 17.h,
                                          //       onTap: Get.find<GeneralController>()
                                          //                   .storageBox
                                          //                   .read('authToken') !=
                                          //               null
                                          //           ? () {
                                          //               // Get.toNamed(PageRoutes
                                          //               //     .videoCallAppointmentScreen);
                                          //               lawyerAppointmentTypesController
                                          //                           .getLawyerAppointmentTypesModel
                                          //                           .data![index]
                                          //                           .id ==
                                          //                       1
                                          //                   ? Get.toNamed(
                                          //                       PageRoutes
                                          //                           .callAppointmentScreen,
                                          //                       parameters: {
                                          //                           "appointmentTypeId":
                                          //                               lawyerAppointmentTypesController
                                          //                                   .getLawyerAppointmentTypesModel
                                          //                                   .data![
                                          //                                       index]
                                          //                                   .id!
                                          //                                   .toString(),
                                          //                           "screenTitle":
                                          //                               "Video Call Appointment"
                                          //                         })
                                          //                   : lawyerAppointmentTypesController
                                          //                               .getLawyerAppointmentTypesModel
                                          //                               .data![
                                          //                                   index]
                                          //                               .id ==
                                          //                           2
                                          //                       ? Get.toNamed(
                                          //                           PageRoutes
                                          //                               .callAppointmentScreen,
                                          //                           parameters: {
                                          //                               "appointmentTypeId": lawyerAppointmentTypesController
                                          //                                   .getLawyerAppointmentTypesModel
                                          //                                   .data![
                                          //                                       index]
                                          //                                   .id!
                                          //                                   .toString(),
                                          //                               "screenTitle":
                                          //                                   "Audio Call Appointment"
                                          //                             })
                                          //                       : lawyerAppointmentTypesController
                                          //                                   .getLawyerAppointmentTypesModel
                                          //                                   .data![
                                          //                                       index]
                                          //                                   .id ==
                                          //                               3
                                          //                           ? Get.toNamed(
                                          //                               PageRoutes
                                          //                                   .chatAppointmentScreen,
                                          //                               parameters: {
                                          //                                   "appointmentTypeId": lawyerAppointmentTypesController
                                          //                                       .getLawyerAppointmentTypesModel
                                          //                                       .data![index]
                                          //                                       .id!
                                          //                                       .toString(),
                                          //                                   "screenTitle":
                                          //                                       "Chat Appointment"
                                          //                                 })
                                          //                           : '';
                                          //             }
                                          //           : () {
                                          //               generalController
                                          //                   .showMessageDialog(
                                          //                       context);
                                          //             },
                                          //     ),
                                          //     SizedBox(
                                          //       width: 27.0,
                                          //     )
                                          //   ],
                                          // ),
                                        );
                                      }),
                                ),
                                // AspectRatio(
                                //   aspectRatio: 4 / 1.3,
                                //   child: ListView.separated(
                                //     scrollDirection: Axis.horizontal,
                                //     shrinkWrap: true,
                                //     itemCount: lawyerAppointmentTypesController
                                //         .getLawyerAppointmentTypesModel.data!.length,
                                //     padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                                //     itemBuilder: (context, position) {
                                //       return InkWell(
                                //         onTap: () {},
                                //         child: Column(
                                //           children: [
                                //             ButtonWidgetTwo(
                                //               borderRadius: 5,
                                //               buttonColor: AppColors.gradientTwo,
                                //               buttonIcon:
                                //                   'assets/icons/🦆 icon _Video_.png',
                                //               buttonText: 'Video Call',
                                //               buttonTextStyle:
                                //                   AppTextStyles.buttonTextStyle6,
                                //               iconHeight: 17.h,
                                //               onTap: () {
                                //                 Get.toNamed(PageRoutes
                                //                     .videoCallAppointmentScreen);
                                //               },
                                //             ),
                                //           ],
                                //         ),
                                //       );
                                //     },
                                //     separatorBuilder: (context, position) {
                                //       return const SizedBox(width: 12);
                                //     },
                                //   ),
                                // ),
                                // Row(
                                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                //   children: [
                                //     Column(
                                //       children: [
                                // ButtonWidgetTwo(
                                //   borderRadius: 5,
                                //   buttonColor: AppColors.gradientTwo,
                                //   buttonIcon: 'assets/icons/🦆 icon _Video_.png',
                                //   buttonText: 'Video Call',
                                //   buttonTextStyle: AppTextStyles.buttonTextStyle6,
                                //   iconHeight: 17.h,
                                //   onTap: () {
                                //     Get.toNamed(
                                //         PageRoutes.videoCallAppointmentScreen);
                                //   },
                                // ),
                                //         const SizedBox(
                                //           height: 4,
                                //         ),
                                //         const Text(
                                //           "30/ 30 minutes",
                                //           style: AppTextStyles.bodyTextStyle6,
                                //         )
                                //       ],
                                //     ),
                                //     Column(
                                //       children: [
                                //         ButtonWidgetTwo(
                                //           borderRadius: 5,
                                //           buttonColor: AppColors.gradientTwo,
                                //           buttonIcon:
                                //               'assets/icons/🦆 icon _Volume Up_.png',
                                //           buttonText: 'Audio Call',
                                //           buttonTextStyle: AppTextStyles.buttonTextStyle6,
                                //           iconHeight: 17.h,
                                //           onTap: () {},
                                //         ),
                                //         const SizedBox(
                                //           height: 4,
                                //         ),
                                //         const Text(
                                //           "30/ 30 minutes",
                                //           style: AppTextStyles.bodyTextStyle6,
                                //         )
                                //       ],
                                //     ),
                                //     Column(
                                //       children: [
                                //         ButtonWidgetTwo(
                                //           borderRadius: 5,
                                //           buttonColor: AppColors.gradientTwo,
                                //           buttonIcon:
                                //               'assets/icons/🦆 icon _comments_.png',
                                //           buttonText: 'Online Shat',
                                //           buttonTextStyle: AppTextStyles.buttonTextStyle6,
                                //           iconHeight: 17.h,
                                //           onTap: () {},
                                //         ),
                                //         const SizedBox(
                                //           height: 4,
                                //         ),
                                //         const Text(
                                //           "30/ 30 minutes",
                                //           style: AppTextStyles.bodyTextStyle6,
                                //         )
                                //       ],
                                //     ),
                                //   ],
                                // ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      DefaultTabController(
                          length: 2, // length of tabs
                          initialIndex: 0,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Theme(
                                  data: ThemeData().copyWith(
                                      dividerColor: AppColors.primaryColor),
                                  child: TabBar(
                                    labelColor: AppColors.white,
                                    unselectedLabelColor:
                                        AppColor.shimmerBaseColor,
                                    // dividerColor: AppColors.primaryColor,
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 6, 0, 6),
                                    indicatorPadding:
                                        const EdgeInsets.fromLTRB(7, 4, 7, 4),
                                    labelStyle:
                                        AppTextStyle.head7TextStyle(context),
                                    unselectedLabelStyle: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodySmall!
                                            .color),
                                    indicator: BoxDecoration(
                                      color: AppColor.primaryColor,
                                    ),
                                    indicatorSize: TabBarIndicatorSize.tab,

                                    indicatorWeight: 4.0,
                                    tabs: const [
                                      Tab(text: 'About'),
                                      Tab(text: 'Reviews'),
                                      // Tab(text: 'Podcast'),
                                      // Tab(text: 'Broadcast'),
                                    ],
                                  ),
                                ),
                                Container(
                                    height: 400,
                                    decoration: const BoxDecoration(
                                      border: Border(
                                        top: BorderSide(
                                            color: AppColors.primaryColor,
                                            width: 1),
                                      ),
                                    ),
                                    child: TabBarView(children: <Widget>[
                                      // About
                                      SingleChildScrollView(
                                        child: Container(
                                          padding: const EdgeInsets.fromLTRB(
                                              18, 12, 18, 18),
                                          child: generalController
                                                      .selectedLawyerForView
                                                      .description !=
                                                  null
                                              ? Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'About ${generalController.selectedLawyerForView.name}',
                                                      style: AppTextStyle
                                                          .head7TextStyle(
                                                              context),
                                                    ),
                                                    SizedBox(height: 14.0),
                                                    Text(
                                                      '${generalController.selectedLawyerForView.description}',
                                                      style: AppTextStyle
                                                          .head3TextStyle(
                                                              context),
                                                    ),
                                                  ],
                                                )
                                              : Center(
                                                  child: Padding(
                                                    padding:
                                                        EdgeInsets.fromLTRB(
                                                            0, 50, 0, 0),
                                                    child: Text("No Data Found",
                                                        style: TextStyle(
                                                            color: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .bodyLarge!
                                                                .color)),
                                                  ),
                                                ),
                                        ),
                                      ),
                                      // Reviews
                                      LawyerReviewsListWidget(
                                        lawyerReviewsSlug:
                                            '${generalController.selectedLawyerForView.userName}',
                                      ),
                                    ]))
                              ])),
                    ],
                  ),
                ),
        );
      });
    });
  }
}
