
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/user/controllers/appoint_controller.dart';
import 'package:get/get.dart';

import 'package:fuodz/consulting/widgets/button_widget.dart';
import 'package:fuodz/betting/app/components/extension.dart';

import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../controllers/lawyer_book_appointment_controller.dart';

// import '../../widgets/appbar_widget.dart';

// class ChatAppointmentScreen extends StatefulWidget {
//   // final num? appointmentTypeId;
//   const ChatAppointmentScreen({
//     super.key,
//     // this.appointmentTypeId,
//   });

//   @override
//   State<ChatAppointmentScreen> createState() => _ChatAppointmentScreenState();
// }

// class _ChatAppointmentScreenState extends State<ChatAppointmentScreen> {
//   final lawyerAppointmentSchdulelogic =
//       Get.put(LawyerAppointmentScheduleController());
//   // final stripePaymentLogic = Get.put(StripePaymentController());

//   var appointmentTypeId = Get.parameters["appointmentTypeId"];
//   String? screenTitle = Get.parameters["screenTitle"];
//   String formattedDate = DateFormat.yMd().format(DateTime.now());
//   String values = 'no';
//   int indexPage = 0;
//   int activeStep = 3;
//   int upperBound = 4;
//   bool boolValue = false;
//   int? value;
//   var selectedSlot;

//   DateTime selectedDate = DateTime.now();

//   var dayToday = DateFormat('EEEE').format(DateTime.now());

//   @override
//   void initState() {
//     super.initState();
//     // log("${Get.parameters['appointmentId']} PARAMETERS");
//     log("$appointmentTypeId PARAMETERS2");
//     print(
//         "${Get.find<GeneralController>().selectedLawyerForView.userName} LawyerUsername1");
//     getMethod(
//         context,
//         '$getLawyerBookAppointment${Get.find<GeneralController>().selectedLawyerForView.userName}/book_appointment',
//         {"appointment_type_id": appointmentTypeId, "date": selectedDate},
//         false,
//         getLawyerBookAppointmentRepo);
//     print("$selectedDate DateNow");
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GetBuilder<LawyerAppointmentScheduleController>(
//         builder: (lawyerBookAppointmentController) {
//       return Scaffold(
//         appBar: PreferredSize(
//           preferredSize: const Size.fromHeight(56),
//           child: AppBarWidget(
//             richTextSpan: TextSpan(
//               text: screenTitle,
//               style: TextStyle(color: AppColor.shimmerBaseColor),
//               children: const <TextSpan>[],
//             ),
//             leadingIcon: Icons.arrow_left,
//             leadingOnTap: () {
//               if (indexPage > 0) {
//                 setState(() {
//                   indexPage--;
//                 });
//               } else {
//                 Get.back();
//                 indexPage = 0;
//               }
//             },
//           ),
//         ),
//         body: SingleChildScrollView(
//           child: Column(
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                     child: SizedBox(
//                       child: Divider(
//                         thickness: 4,
//                         height: 4,
//                         color: indexPage >= 0
//                             ? PaintColor.PaintNeon
//                             : PaintColor.PaintBlue,
//                       ),
//                     ),
//                   ),
//                   Container(
//                     height: 21,
//                     width: 21,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: indexPage >= 0
//                           ? PaintColor.PaintNeon
//                           : PaintColor.PaintBlue,
//                     ),
//                   ),
//                   Expanded(
//                     child: SizedBox(
//                       child: Divider(
//                         thickness: 4,
//                         height: 4,
//                         color: indexPage >= 1
//                             ? PaintColor.PaintNeon
//                             : PaintColor.PaintBlue,
//                       ),
//                     ),
//                   ),
//                   Container(
//                     height: 21,
//                     width: 21,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: indexPage >= 1
//                           ? PaintColor.PaintNeon
//                           : PaintColor.PaintBlue,
//                     ),
//                   ),
//                   Expanded(
//                     child: SizedBox(
//                       child: Divider(
//                         thickness: 4,
//                         height: 4,
//                         color: indexPage >= 2
//                             ? PaintColor.PaintNeon
//                             : PaintColor.PaintBlue,
//                       ),
//                     ),
//                   ),
//                   Container(
//                     height: 21,
//                     width: 21,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: indexPage >= 2
//                           ? PaintColor.PaintNeon
//                           : PaintColor.PaintBlue,
//                     ),
//                   ),
//                   Expanded(
//                     child: SizedBox(
//                       child: Divider(
//                         thickness: 4,
//                         height: 4,
//                         color: indexPage >= 3
//                             ? PaintColor.PaintNeon
//                             : PaintColor.PaintBlue,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               indexPage == 0
//                   ? personalInformation()
//                   : indexPage == 1
//                       ? !lawyerBookAppointmentController
//                               .getLawyerBookAppointmentLoader
//                           ? Padding(
//                               padding: EdgeInsets.fromLTRB(0, 250.h, 0, 250.0),
//                               child: CircularProgressIndicator(
//                                 backgroundColor: AppColors.transparent,
//                                 color: PaintColor.PaintNeon,
//                               ),
//                             )
//                           : timeSchedule()
//                       : indexPage == 2
//                           ? paymentMethod()
//                           : paymentMethod(),
//             ],
//           ),
//         ),
//       );
//     });
//   }

//   // Review and Rating
//   Widget reviewAndRating() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Rate This Lawyer",
//             style: AppTextStyles.headingTextStyle4,
//           ),
//           Container(
//             margin: const EdgeInsets.fromLTRB(0, 30, 0, 18),
//             padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
//             decoration: BoxDecoration(
//                 color: AppColors.offWhite,
//                 borderRadius: BorderRadius.circular(10)),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   "Communication",
//                   style: AppTextStyles.subHeadingTextStyle1,
//                 ),
//                 Icon(Icons.star),
//               ],
//             ),
//           ),
//           Container(
//             margin: const EdgeInsets.fromLTRB(0, 0, 0, 30),
//             padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
//             decoration: BoxDecoration(
//                 color: AppColors.offWhite,
//                 borderRadius: BorderRadius.circular(10)),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   "Professional Skills",
//                   style: AppTextStyles.subHeadingTextStyle1,
//                 ),
//                 Icon(Icons.star),
//               ],
//             ),
//           ),
//           TextField(
//             style: AppTextStyles.hintTextStyle1,
//             maxLines: 5,
//             // controller: controller,
//             decoration: InputDecoration(
//               hintText: "Write your Feedback here",
//               hintStyle: AppTextStyles.hintTextStyle1,
//               labelStyle: AppTextStyles.hintTextStyle1,
//               contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
//               isDense: true,
//               border: OutlineInputBorder(
//                 borderSide:
//                     const BorderSide(width: 1, color: AppColors.primaryColor),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderSide:
//                     const BorderSide(width: 1, color: AppColors.primaryColor),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               errorBorder: OutlineInputBorder(
//                 borderSide:
//                     const BorderSide(width: 1, color: AppColors.primaryColor),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderSide:
//                     const BorderSide(width: 1, color: AppColors.primaryColor),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//           ),
//           const SizedBox(height: 30),
//           ButtonWidgetOne(
//               onTap: () {
//                 setState(() {
//                   indexPage++;
//                 });
//               },
//               buttonText: "Continue",
//               buttonTextStyle: AppTextStyles.bodyTextStyle8,
//               borderRadius: 10,
//               buttonColor: AppColors.primaryColor),
//         ],
//       ),
//     );
//   }

//   // Payment Complete Thank You
//   Widget paymentThankYou() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
//       child: Column(
//         children: [
//           Container(
//             width: double.infinity,
//             decoration: BoxDecoration(
//               color: AppColors.offWhite,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Column(
//               children: [
//                 Container(
//                   margin: const EdgeInsets.fromLTRB(0, 36, 0, 24),
//                   padding: const EdgeInsets.all(10),
//                   decoration: const BoxDecoration(
//                       shape: BoxShape.circle, color: AppColors.primaryColor),
//                   child: const Icon(
//                     Icons.check,
//                     size: 36,
//                     color: AppColors.offWhite,
//                   ),
//                 ),
//                 const Text(
//                   "Thank You",
//                   style: AppTextStyles.headingTextStyle3,
//                 ),
//                 const SizedBox(height: 8),
//                 const Text(
//                   "For your payment 50",
//                   style: AppTextStyles.bodyTextStyle2,
//                 ),
//                 const SizedBox(height: 36),
//               ],
//             ),
//           ),
//           const SizedBox(height: 36),
//           Text(
//             "Your Video Call Starts",
//             style: AppTextStyles.bodyTextStyle2,
//           ),
//           const SizedBox(height: 8),
//           Text(
//             "00:55",
//             style: AppTextStyles.bodyTextStyle9,
//           ),
//           const SizedBox(height: 36),
//           ButtonWidgetOne(
//               onTap: () {
//                 setState(() {
//                   indexPage++;
//                 });
//               },
//               buttonText: "Try Again",
//               buttonTextStyle: AppTextStyles.bodyTextStyle8,
//               borderRadius: 10,
//               buttonColor: AppColors.primaryColor),
//         ],
//       ),
//     );
//   }

// // Payment Method
//   Widget paymentMethod() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Choose your Payment Method",
//             style: AppTextStyles.headingTextStyle4,
//           ),
//           Container(
//             margin: const EdgeInsets.fromLTRB(0, 20, 0, 20),
//             padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
//             decoration: BoxDecoration(
//               gradient: AppColors.gradientThree,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   "Total you have to pay: ",
//                   style: AppTextStyles.subHeadingTextStyle1,
//                 ),
//                 Text(
//                   "\$ ${Get.find<LawyerAppointmentScheduleController>().getLawyerAppointmentScheduleModel.data!.schedule!.fee.toString()}",
//                   style: AppTextStyles.subHeadingTextStyle2,
//                 )
//               ],
//             ),
//           ),
//           DecoratedBox(
//             decoration: BoxDecoration(
//               color: AppColors.offWhite, //background color of dropdown button
//               border: Border.all(
//                   color: AppColors.primaryColor,
//                   width: 1), //border of dropdown button
//               borderRadius:
//                   BorderRadius.circular(10), //border raiuds of dropdown button
//             ),
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
//               child: DropdownButtonHideUnderline(
//                 child: DropdownButtonFormField(
//                   value: "Stripe",
//                   decoration: const InputDecoration.collapsed(hintText: ''),
//                   items: [
//                     //add items in the dropdown
//                     DropdownMenuItem(
//                       value: "Stripe",
//                       child: Row(
//                         children: [
//                           Image.asset(
//                               "assets/icons/mastercard-full-svgrepo-com 1.png"),
//                           const SizedBox(
//                             width: 8,
//                           ),
//                           const Text("Stripe"),
//                         ],
//                       ),
//                     ),
//                   ],
//                   onTap: () async {},
//                   onChanged: (value) async {
//                     //get value when changed
//                     print("You have selected $value");
//                   },
//                   icon: const Icon(
//                     Icons.keyboard_arrow_down,
//                     color: AppColors.secondaryColor,
//                   ),
//                   iconEnabledColor: Colors.white, //Icon color
//                   style: AppTextStyles.subHeadingTextStyle1,
//                   dropdownColor: AppColors.white, //dropdown background color
//                   isExpanded: true, //make true to make width 100%
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 20),
//         ],
//       ),
//     );
//   }

// // Time Schedule
//   Widget timeSchedule() {
//     return Padding(
//       padding: EdgeInsets.fromLTRB(18.0, 18.h, 18.0, 18.0),
//       child: Column(
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               SizedBox(height: 18.0),
//               Row(
//                 children: [
//                   Text(
//                     "$dayToday / ",
//                     textAlign: TextAlign.start,
//                     style: AppTextStyles.subHeadingTextStyle1,
//                   ),
//                   Text(
//                     "${selectedDate.toLocal()}".split(' ')[0],
//                     textAlign: TextAlign.start,
//                     style: AppTextStyles.subHeadingTextStyle1,
//                   ),
//                 ],
//               ),
//               SizedBox(height: 18.0),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Expanded(
//                     child: Container(
//                       width: double.infinity,
//                       padding: EdgeInsets.fromLTRB(0, 18.h, 0, 18.0),
//                       decoration: BoxDecoration(
//                           color: AppColors.offWhite.withOpacity(0.4),
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(color: AppColors.primaryColor)),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           const Text(
//                             "Lawyer",
//                             style: AppTextStyles.headingTextStyle2,
//                           ),
//                           Text(
//                             Get.find<GeneralController>()
//                                 .selectedLawyerForView
//                                 .name!,
//                             textAlign: TextAlign.center,
//                             style: AppTextStyles.subHeadingTextStyle1,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 18),
//                   Expanded(
//                     child: Container(
//                       width: double.infinity,
//                       padding: EdgeInsets.fromLTRB(0, 18.h, 0, 18.0),
//                       decoration: BoxDecoration(
//                           color: AppColors.offWhite.withOpacity(0.4),
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(color: AppColors.primaryColor)),
//                       child: Column(
//                         children: [
//                           Text(
//                             "\$ ${Get.find<LawyerAppointmentScheduleController>().getLawyerAppointmentScheduleModel.data!.schedule!.fee!}",
//                             style: AppTextStyles.headingTextStyle2,
//                           ),
//                           Text(
//                             "${Get.find<LawyerAppointmentScheduleController>().getLawyerAppointmentScheduleModel.data!.schedule!.appointmentType!.displayName} Fee",
//                             style: AppTextStyles.subHeadingTextStyle1,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 18),
//               ButtonWidgetOne(
//                   onTap: () {
//                     setState(() {
//                       indexPage++;
//                     });
//                   },
//                   buttonText: "Continue",
//                   buttonTextStyle: AppTextStyles.bodyTextStyle8,
//                   borderRadius: 10,
//                   buttonColor: AppColors.primaryColor),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

// // Personal Information
//   Widget personalInformation() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "Enter Your Information",
//             style: TextStyle(color: AppColor.shimmerBaseColor),
//           ),
//           const SizedBox(height: 18),
//           TextField(
//             style: AppTextStyles.hintTextStyle1,
//             maxLines: 5,
//             controller: Get.find<LawyerAppointmentScheduleController>()
//                 .liveChatQuestionFieldController,
//             decoration: InputDecoration(
//               hintText: "Write your Question here",
//               hintStyle: TextStyle(color: AppColor.shimmerBaseColor),
//               labelStyle: TextStyle(color: AppColor.shimmerBaseColor),
//               contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
//               isDense: true,
//               border: OutlineInputBorder(
//                 borderSide: BorderSide(width: 1, color: PaintColor.PaintBlue),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderSide: BorderSide(width: 1, color: PaintColor.PaintBlue),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               errorBorder: OutlineInputBorder(
//                 borderSide: BorderSide(width: 1, color: PaintColor.PaintBlue),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderSide: BorderSide(width: 1, color: PaintColor.PaintBlue),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           Text(
//             "Do you have image with you?",
//             style: TextStyle(color: AppColor.shimmerBaseColor),
//           ),
//           const SizedBox(height: 10),
//           Row(
//             children: [
//               Expanded(
//                 child: RadioListTile(
//                   title: Text(
//                     "No",
//                     style: TextStyle(color: AppColor.shimmerBaseColor),
//                   ),
//                   activeColor: PaintColor.PaintNeon,
//                   selected: true,
//                   value: "no",
//                   groupValue: values,
//                   onChanged: (value) {
//                     setState(() {
//                       values = value.toString();
//                     });
//                   },
//                 ),
//               ),
//               Expanded(
//                 child: RadioListTile(
//                   title: const Text(
//                     "Yes",
//                     style: AppTextStyles.bodyTextStyle7,
//                   ),
//                   activeColor: PaintColor.PaintNeon,
//                   value: "yes",
//                   groupValue: values,
//                   onChanged: (value) {
//                     setState(() {
//                       values = value.toString();
//                     });
//                   },
//                 ),
//               ),
//             ],
//           ),
//           values == 'no'
//               ? Container(
//                   margin: const EdgeInsets.fromLTRB(0, 10, 0, 24),
//                 )
//               : Padding(
//                   padding: const EdgeInsets.all(14),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         "Upload your Image",
//                         style: TextStyle(color: AppColor.shimmerBaseColor),
//                       ),
//                       const SizedBox(width: 10),
//                       Icon(Icons.upload_file_outlined),
//                     ],
//                   ),
//                 ),
//           SizedBox(
//             height: 10,
//           ),
//           ButtonWidgetOne(
//               onTap: () {
//                 setState(() {
//                   indexPage++;
//                 });
//               },
//               buttonText: "Continue",
//               buttonTextStyle: AppTextStyles.bodyTextStyle8,
//               borderRadius: 10,
//               buttonColor: AppColors.primaryColor),
//         ],
//       ),
//     );
//   }

//   /// Returns the next button.
//   Widget nextButton() {
//     return SuperButton(
//       title: 'Next',
//       onPressed: () {
//         // Increment activeStep, when the next button is tapped. However, check for upper bound.
//         if (activeStep < upperBound) {
//           setState(() {
//             activeStep++;
//           });
//         }
//       },
//     );
//   }

//   /// Returns the previous button.
//   Widget previousButton() {
//     return SuperButton(
//       title: 'Prev',
//       onPressed: () {
//         if (activeStep > 0) {
//           setState(() {
//             activeStep--;
//           });
//         }
//       },
//     );
//   }

//   Widget header() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.orange,
//         borderRadius: BorderRadius.circular(5),
//       ),
//       child: Row(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Text(
//               headerText(),
//               style: const TextStyle(
//                 color: Colors.black,
//                 fontSize: 20,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Returns the header text based on the activeStep.
//   String headerText() {
//     switch (activeStep) {
//       case 1:
//         return 'Preface';

//       case 2:
//         return 'Table of Contents';

//       case 3:
//         return 'About the Author';

//       case 4:
//         return 'Publisher Information';

//       case 5:
//         return 'Reviews';

//       case 6:
//         return 'Chapters #1';

//       default:
//         return 'Introduction';
//     }
//   }
// }

import '../../widgets/appbar_widget.dart';

class ChatAppointmentScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChatAppointmentController());

    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBarWidget(
          richTextSpan: TextSpan(
            text: controller.screenTitle,
            style: TextStyle(color: AppColor.shimmerBaseColor),
            children: const <TextSpan>[],
          ),
          leadingIcon: Icons.arrow_left,
          leadingOnTap: () {
            // Once booked, back leaves the page: it must not offer to pay again.
            if (controller.indexPage.value > 0 &&
                controller.indexPage.value < 3) {
              controller.indexPage.value--;
            } else {
              Get.back();
              controller.indexPage.value = 0;
            }
          },
        ),
      ),
      body: Obx(() {
        return SingleChildScrollView(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      child: Divider(
                        thickness: 4,
                        height: 4,
                        color: controller.indexPage.value >= 0
                            ? PaintColor.PaintNeon
                            : PaintColor.PaintBlue,
                      ),
                    ),
                  ),
                  Container(
                    height: 21,
                    width: 21,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: controller.indexPage.value >= 0
                          ? PaintColor.PaintNeon
                          : PaintColor.PaintBlue,
                    ),
                  ),
                  Expanded(
                    child: SizedBox(
                      child: Divider(
                        thickness: 4,
                        height: 4,
                        color: controller.indexPage.value >= 1
                            ? PaintColor.PaintNeon
                            : PaintColor.PaintBlue,
                      ),
                    ),
                  ),
                  Container(
                    height: 21,
                    width: 21,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: controller.indexPage.value >= 1
                          ? PaintColor.PaintNeon
                          : PaintColor.PaintBlue,
                    ),
                  ),
                  Expanded(
                    child: SizedBox(
                      child: Divider(
                        thickness: 4,
                        height: 4,
                        color: controller.indexPage.value >= 2
                            ? PaintColor.PaintNeon
                            : PaintColor.PaintBlue,
                      ),
                    ),
                  ),
                  Container(
                    height: 21,
                    width: 21,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: controller.indexPage.value >= 2
                          ? PaintColor.PaintNeon
                          : PaintColor.PaintBlue,
                    ),
                  ),
                  Expanded(
                    child: SizedBox(
                      child: Divider(
                        thickness: 4,
                        height: 4,
                        color: controller.indexPage.value >= 3
                            ? PaintColor.PaintNeon
                            : PaintColor.PaintBlue,
                      ),
                    ),
                  ),
                ],
              ),
              controller.indexPage.value == 0
                  ? personalInformation(controller)
                  : controller.indexPage.value == 1
                      ? timeSchedule(controller)
                      : controller.indexPage.value == 2
                          ? paymentMethod(controller)
                          : paymentThankYou(controller),
            ],
          ),
        );
      }),
    );
  }

  Widget personalInformation(ChatAppointmentController controller) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Enter Your Information",
            style: TextStyle(color: AppColor.shimmerBaseColor),
          ),
          const SizedBox(height: 18),
          CutCard(
            painter: RectangleCard(),
            child: TextField(
              style: AppTextStyles.hintTextStyle1,
              maxLines: 5,
              controller: Get.find<LawyerAppointmentScheduleController>()
                  .liveChatQuestionFieldController,
              decoration: InputDecoration(
                hintText: "Write your Question here",
                hintStyle: TextStyle(color: AppColor.shimmerBaseColor),
                labelStyle: TextStyle(color: AppColor.shimmerBaseColor),
                contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                isDense: true,
                border: InputBorder.none
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Do you have image with you?",
            style: TextStyle(color: AppColor.shimmerBaseColor),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: RadioListTile(
                  title: Text(
                    "No",
                    style: TextStyle(color: AppColor.shimmerBaseColor),
                  ),
                  activeColor: PaintColor.PaintNeon,
                  selected: true,
                  value: "no",
                  groupValue: controller.values.value,
                  onChanged: (value) {
                    controller.values.value = value.toString();
                  },
                ),
              ),
              Expanded(
                child: RadioListTile(
                  title: const Text(
                    "Yes",
                    style: AppTextStyles.bodyTextStyle7,
                  ),
                  activeColor: PaintColor.PaintNeon,
                  value: "yes",
                  groupValue: controller.values.value,
                  onChanged: (value) {
                    controller.values.value = value.toString();
                  },
                ),
              ),
            ],
          ),
          controller.values.value == 'no'
              ? Container(
                  margin: const EdgeInsets.fromLTRB(0, 10, 0, 24),
                )
              : Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Upload your Image",
                        style: TextStyle(color: AppColor.shimmerBaseColor),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.upload_file_outlined,color: PaintColor.iconColor2,),
                    ],
                  ),
                ),
          SizedBox(
            height: 10,
          ),
          ButtonWidgetOne(
              onTap: () {
                controller.next();
              },
              buttonText: "Continue",
              buttonTextStyle: AppTextStyles.bodyTextStyle8,
              borderRadius: 10,
              buttonColor: AppColors.primaryColor),
        ],
      ),
    );
  }

  Widget timeSchedule(ChatAppointmentController controller) {
    final today = DateUtils.dateOnly(DateTime.now());
    return Padding(
      padding: EdgeInsets.fromLTRB(18.0, 18.h, 18.0, 18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Choose Date & Time",
            style: TextStyle(color: PaintColor.textColor),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final t in controller.types)
                _choice(
                  t.displayName ?? '',
                  controller.typeId.value == t.id?.toInt(),
                  () => controller.chooseType(t.id?.toInt() ?? 0),
                ),
            ],
          ),
          const SizedBox(height: 10),
          CutCard(
            painter: CustomLawyerCard(),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Theme(
                data: ThemeData.dark().copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: Colors.white,
                    onPrimary: Colors.black,
                  ),
                ),
                child: CalendarDatePicker(
                  initialDate: controller.selectedDate.value,
                  firstDate: today,
                  lastDate: today.add(const Duration(days: 364)),
                  onDateChanged: controller.chooseDate,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "${controller.dayToday.value} / ${controller.formattedDate.value}",
            style: TextStyle(color: PaintColor.textColor),
          ),
          const SizedBox(height: 15),
          timeSlotWidget(controller),
          const SizedBox(height: 20),
          ButtonWidgetOne(
              onTap: controller.next,
              buttonText: "Continue",
              buttonTextStyle: AppTextStyles.bodyTextStyle8,
              borderRadius: 10,
              buttonColor: AppColors.primaryColor),
        ],
      ),
    );
  }

  Widget _choice(String text, bool chosen, VoidCallback onTap) => ChoiceChip(
        label: Text(text),
        selected: chosen,
        showCheckmark: false,
        labelStyle: TextStyle(color: chosen ? Colors.black : Colors.white),
        selectedColor: Colors.white,
        backgroundColor: PaintColor.appBarColor,
        onSelected: (_) => onTap(),
      );

  Widget timeSlotWidget(ChatAppointmentController controller) {
    if (controller.loading.value) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    final slots = controller.schedule.value?.scheduleSlots ?? [];
    if (controller.schedule.value == null ||
        (controller.needsTime && slots.isEmpty)) {
      return Text(
        "No free time on this day. Please choose another day.",
        style: TextStyle(color: PaintColor.textColor),
      );
    }
    if (!controller.needsTime) {
      return Text(
        "A chat has no fixed time.",
        style: TextStyle(color: PaintColor.textColor),
      );
    }
    return Wrap(
      spacing: 8,
      children: [
        for (final s in slots)
          _choice(
            s.startTime ?? '',
            controller.slotId.value == s.id?.toInt(),
            () => controller.slotId.value = s.id?.toInt() ?? 0,
          ),
      ],
    );
  }

  Widget _line(String name, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: const TextStyle(color: Colors.white60)),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: TextStyle(color: PaintColor.textColor),
              ),
            ),
          ],
        ),
      );

  Widget paymentMethod(ChatAppointmentController controller) {
    final lawyer = Get.find<GeneralController>().selectedLawyerForView;
    final type = controller.types
        .firstWhereOrNull((t) => t.id?.toInt() == controller.typeId.value);
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line("Lawyer", lawyer.name ?? ''),
          _line("Appointment", type?.displayName ?? ''),
          _line("Date", controller.formattedDate.value),
          if (controller.slot != null)
            _line("Time",
                "${controller.slot!.startTime} - ${controller.slot!.endTime}"),
          _line("Fee", "\$ ${controller.schedule.value?.fee ?? 0}"),
          _line("Pay with", "Wallet"),
          const SizedBox(height: 24),
          controller.booking.value
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : ButtonWidgetOne(
                  onTap: controller.book,
                  buttonText: "Book",
                  buttonTextStyle: AppTextStyles.bodyTextStyle8,
                  borderRadius: 10,
                  buttonColor: AppColors.primaryColor),
        ],
      ),
    );
  }

  Widget paymentThankYou(ChatAppointmentController controller) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 80, 18, 18),
      child: Column(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.white, size: 80),
          const SizedBox(height: 20),
          Text(
            "Thank you! Your appointment is booked.",
            textAlign: TextAlign.center,
            style: TextStyle(color: PaintColor.textColor),
          ),
          const SizedBox(height: 8),
          const Text(
            "You can see it in Appointment History.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 24),
          ButtonWidgetOne(
              onTap: () => Get.back(),
              buttonText: "Done",
              buttonTextStyle: AppTextStyles.bodyTextStyle8,
              borderRadius: 10,
              buttonColor: AppColors.primaryColor),
        ],
      ),
    );
  }
}
