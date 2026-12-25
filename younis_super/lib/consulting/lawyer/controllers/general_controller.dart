// import 'dart:io';
// import 'dart:math' as math;

// import 'package:flutter/material.dart';
// import 'package:fuodz/consulting/models/lawyer_model.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:fuodz/consulting/config/app_font.dart';
// import 'package:fuodz/betting/app/components/extension.dart';

// import '../../config/app_colors.dart';
// import '../../models/lawyer_appointment_history_model.dart';
// // import '../../models/logged_in_lawyer_model.dart';
// import '../../models/logged_in_user_model.dart';
// import '../routes.dart';
// import '../screens/agora_call/get_agora_token_model.dart';
// import '../../widgets/custom_dialog.dart';

// class GeneralController extends GetxController {
//   bool formLoaderController = false;

//   updateFormLoaderController(bool newValue) {
//     formLoaderController = newValue;
//     update();
//   }

//   bool callLoaderController = false;

//   updateCallLoaderController(bool newValue) {
//     callLoaderController = newValue;
//     update();
//   }

//   bool appointmentStatusLoaderController = false;

//   updateAppointmentStatusLoaderController(bool newValue) {
//     appointmentStatusLoaderController = newValue;
//     update();
//   }

//   ///---appbar-open
//   String? appBarSelectedCountryCode = '+92';

//   updateAppBarSelectedCountryCode(String? newValue) {
//     appBarSelectedCountryCode = newValue;
//     update();
//   }

//   ///---appbar-close

//   ///--focus-out
//   focusOut(BuildContext context) {
//     FocusScopeNode currentFocus = FocusScope.of(context);
//     if (!currentFocus.hasPrimaryFocus) {
//       currentFocus.unfocus();
//     }
//   }

//   GetLoggedInLawyerDataModel?
//       currentLawyerModel; //  for saving all-generic-app-data

//   ///---random-string-open
//   String chars =
//       'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
//   math.Random rnd = math.Random();

//   String getRandomString(int length) => String.fromCharCodes(Iterable.generate(
//       length, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));

//   int callerType = 2;

//   updateCallerType(int i) {
//     callerType = i;
//     update();
//   }

//   Map<String, dynamic>? appointmentObject;

//   GetAgoraTokenModel getAgoraTokenModel = GetAgoraTokenModel();
//   bool? goForCall = true;

//   updateGoForCall(bool? newValue) {
//     goForCall = newValue;
//     update();
//   }

//   String? channelForCall;
//   String? tokenForCall;

//   updateTokenForCall(String? newValueToken) {
//     tokenForCall = newValueToken;
//     update();
//   }

//   updateChannelForCall(String? newValueChannel) {
//     channelForCall = newValueChannel;
//     update();
//   }

//   int? userIdForSendNotification;

//   updateUserIdForSendNotification(int? newValue) {
//     userIdForSendNotification = newValue;
//     update();
//   }

//   int? appointmentIdForSendNotification;

//   updateAppointmentIdForSendNotification(int? newValue) {
//     appointmentIdForSendNotification = newValue;
//     update();
//   }

//   dynamic displayDateTime(dateandTime) {
//     return DateFormat('dd.MM.yyyy HH:mm')
//         .format(DateTime.parse(dateandTime).toLocal());
//   }

//   dynamic displayDate(date) {
//     return DateFormat('dd.MM.yyyy').format(DateTime.parse(date).toLocal());
//   }

//   String? notificationTitle;
//   String? notificationBody;
//   String? notificationRouteApp;
//   String? notificationRouteWeb;
//   String? sound;

//   updateNotificationBody(String? newTitle, String? newBody, String? newRouteApp,
//       String? newRouteWeb, String? newSound) {
//     notificationTitle = newTitle;
//     notificationBody = newBody;
//     notificationRouteApp = newRouteApp;
//     notificationRouteWeb = newRouteWeb;
//     sound = newSound;
//     update();
//   }

//   ///------------------------------- pagination-check
//   bool getPaginationProgressCheck = false;

//   changeGetPaginationProgressCheck(bool value) {
//     getPaginationProgressCheck = value;
//     update();
//   }

//   //-----------------------------selected Appointment History for detail view
//   LawyerAppointmentHistoryModel selectedAppointmentHistoryForView =
//       LawyerAppointmentHistoryModel();
//   updateSelectedAppointmentHistoryForView(
//     LawyerAppointmentHistoryModel newValue,
//   ) {
//     selectedAppointmentHistoryForView = newValue;
//     update();
//   }

//   ///-------------------------------server-check
//   bool serverErrorCheck = true;

//   changeServerErrorCheck(bool value) {
//     serverErrorCheck = value;
//     update();
//   }

//   ///------------------------------- loader-check
//   bool loaderCheck = false;

//   changeLoaderCheck(bool value) {
//     loaderCheck = value;
//     update();
//   }

//   showSnackBar(String content) {
//     return SnackBar(
//       content: Text(
//         content,
//         style: TextStyle(
//           fontFamily: AppFont.primaryFontFamily,
//           fontSize: 14.sp,
//           fontWeight: FontWeight.w500,
//           color: AppColors.white,
//         ),
//       ),
//       backgroundColor: (AppColors.secondaryColor),
//       behavior: SnackBarBehavior.floating,
//       elevation: 10,
//       // action: SnackBarAction(
//       //   label: 'dismiss',
//       //   onPressed: () {},
//       // ),
//       margin: const EdgeInsets.all(8),
//     );
//   }

//   //---------------- logged-in-user
//   // ignore: prefer_typing_uninitialized_variables
//   // var signInUserToken;

//   showMessageDialog(BuildContext context) {
//     return showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return CustomDialogBox(
//           title: "Please Sign In First",
//           titleColor: AppColors.customDialogInfoColor,
//           descriptions: '',
//           text: "Sign In",
//           functionCall: () {
//             Get.back();
//             Get.toNamed(PageRoutes.signinScreen);
//           },
//           img: 'assets/icons/error.png',
//         );
//       },
//     );
//   }

//   String? inAppWebService;
//   String? notificationMenteeId, notificationFee;
// }
