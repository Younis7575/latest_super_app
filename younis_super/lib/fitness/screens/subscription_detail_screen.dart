// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:fuodz/fitness/extensions/extension_util/num_extensions.dart';
// import 'package:fuodz/fitness/extensions/common.dart';
// import 'package:fuodz/fitness/extensions/decorations.dart';
// import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
// import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
// import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
// import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
// import 'package:fuodz/fitness/extensions/text_styles.dart';
// import 'package:fuodz/fitness/extensions/widgets.dart';
// import 'package:fuodz/fitness/screens/no_data_screen.dart';
// import 'package:fuodz/fitness/screens/subscribe_screen.dart';
// import 'package:fuodz/fitness/utils/app_colors.dart';
// import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
// import 'package:fuodz/fitness/extensions/app_button.dart';
// import 'package:fuodz/fitness/extensions/constants.dart';
// import 'package:fuodz/fitness/main.dart';

// import 'package:fuodz/fitness/models/subscribePlan_response.dart';
// import 'package:fuodz/fitness/network/rest_api.dart';
// import 'package:fuodz/fitness/utils/app_common.dart';
// import 'package:fuodz/fitness/utils/app_constants.dart';
// import 'package:fuodz/fitness/utils/app_images.dart';

// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/fitness/extensions/extension_util/num_extensions.dart';
// import 'package:fuodz/fitness/extensions/common.dart';
// import 'package:fuodz/fitness/extensions/decorations.dart';
// import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
// import 'package:fuodz/fitness/extensions/text_styles.dart';
// import 'package:fuodz/fitness/screens/no_data_screen.dart';
// import 'package:fuodz/fitness/screens/subscribe_screen.dart';
// import 'package:fuodz/fitness/utils/app_colors.dart';
// import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
// import 'package:fuodz/fitness/extensions/app_button.dart';
// import 'package:fuodz/fitness/models/subscribePlan_response.dart';
// import 'package:fuodz/fitness/network/rest_api.dart';
// import 'package:fuodz/fitness/utils/app_common.dart';



// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:fuodz/fitness/extensions/decorations.dart';
// import 'package:fuodz/fitness/extensions/text_styles.dart';
// import 'package:fuodz/fitness/models/subscribePlan_response.dart';
// import 'package:fuodz/fitness/screens/no_data_screen.dart';
// import 'package:fuodz/fitness/screens/subscribe_screen.dart';
// import 'package:fuodz/fitness/utils/app_colors.dart';
// import 'package:fuodz/fitness/utils/app_common.dart';
// import 'package:fuodz/fitness/utils/app_images.dart';
// import 'package:get/get.dart';

// // Controller Class
// class SubscriptionDetailController extends GetxController {
//   var mSubscriptionPlanList = <SubscriptionPlan>[].obs;
//   var select = true.obs;
//   var page = 1.obs;
//   var isLastPage = false.obs;
//   var numPage;

//   ScrollController scrollController = ScrollController();

//   @override
//   void onInit() {
//     super.onInit();
//     init();
//     scrollController.addListener(_scrollListener);
//   }

//   void _scrollListener() {
//     if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
//       if (page < numPage!) {
//         page++;
//         init();
//       }
//     }
//   }

//   void init() async {
//     await getSubscriptionList();
//   }

//   Future<void> getSubscriptionList() async {
//     // appStore.setLoading(true);
//     getSubScriptionPlanList(page: page.value).then((value) {
//       // appStore.setLoading(false);
//       numPage = value.pagination!.totalPages;
//       isLastPage.value = false;

//       if (page.value == 1) {
//         mSubscriptionPlanList.clear();
//       }
//       Iterable it = value.data!;
//       it.map((e) => mSubscriptionPlanList.add(e)).toList();
//     }).catchError((e) {
//       isLastPage.value = true;
//       // appStore.setLoading(false);
//     });
//   }

//   Future<void> cancelPackage() async {
//     Map req = {
//       // "id": userStore.subscriptionDetail.value?.subscriptionPlan?.id, // Ensure you're using .value to unwrap Rx
//     };
//     await cancelPlanApi(req).then((value) async {
//       // await getUSerDetail(userStore.userId.value,; // Pass required parameters here
//       Get.back();
//     }).catchError((e) {
//       print(e.toString());
//     });
//   }

//   Color getTextColor(String? state) {
//     switch (state) {
//       case ACTIVE:
//         return GreenColor;
//       case INACTIVE:
//         return Colors.grey;
//       case CANCELLED:
//         return RedColor;
//       case EXPIRED:
//         return YellowColor;
//       default:
//         return Colors.black;
//     }
//   }

//   Color getBgColor(String? state) {
//     switch (state) {
//       case ACTIVE:
//         return GreenColor.withOpacity(0.15);
//       case INACTIVE:
//         return Colors.grey.withOpacity(0.10);
//       case CANCELLED:
//         return RedColor.withOpacity(0.10);
//       case EXPIRED:
//         return YellowColor.withOpacity(0.5);
//       default:
//         return Colors.black;
//     }
//   }

//   @override
//   void onClose() {
//     scrollController.dispose();
//     super.onClose();
//   }
// }

// // SubscriptionDetailScreen
// class SubscriptionDetailScreen extends StatelessWidget {
//   final SubscriptionPlan? mList;
//   final SubscriptionDetailController controller = Get.put(SubscriptionDetailController());

//   SubscriptionDetailScreen({super.key, this.mList});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: appBarWidget( "SubscriptionPlans",
//           context: context,
//           bottom: PreferredSize(
//             preferredSize: Size.fromHeight(45),
//             child: Container(
//               decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.dividerColor))),
//               child: Row(
//                 children: [
//                   Obx(() => Container(
//                     padding: EdgeInsets.only(bottom: 8),
//                     decoration: BoxDecoration(border: Border(bottom: BorderSide(width: 1.5, color: controller.select.value ? primaryColor : Colors.transparent))),
//                     child: Text( "Active", style: boldTextStyle(color: controller.select.value ? primaryColor : textSecondaryColorGlobal)).center(),
//                   ).onTap(() {
//                     controller.select.value = true;
//                   }).expand()),
//                   Obx(() => Container(
//                     padding: EdgeInsets.only(bottom: 8),
//                     decoration: BoxDecoration(border: Border(bottom: BorderSide(width: 1.5, color: controller.select.value ? Colors.transparent : primaryColor))),
//                     child: Text( "History", style: boldTextStyle(color: controller.select.value ? textSecondaryColorGlobal : primaryColor)).center(),
//                   ).onTap(() {
//                     controller.select.value = false;
//                   }).expand()),
//                 ],
//               ).paddingSymmetric(horizontal: 16),
//             ),
//           )),
//       body: Obx(() {
//         return controller.select.value
//             ? userStore.subscriptionDetail.value?.subscriptionPlan == null || userStore.subscriptionDetail.value?.subscriptionPlan?.status == "inactive"
//             ? 
//             Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Image.asset(no_data_found),
//             20.height,
//             Text( "SubscriptionMsg", style: boldTextStyle(size: 16, color: textSecondaryColorGlobal)),
//             50.height,
//             AppButton(
//               text:  "ViewPlans",
//               color: primaryColor,
//               onTap: () {
//                 SubscribeScreen().launch(context, pageRouteAnimation: PageRouteAnimation.Fade);
//               },
//             ).paddingAll(16),
//           ],
//         )
//             : SingleChildScrollView(
//           child: Column(
//             children: [
//               16.height,
//               Container(
//                 padding: EdgeInsets.all(16),
//                 decoration: boxDecorationWithRoundedCorners(),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(userStore.subscriptionDetail.value!.subscriptionPlan!.packageName.validate(), style: boldTextStyle()).expand(),
//                         PriceWidget(price: userStore.subscriptionDetail.value!.subscriptionPlan!.totalAmount.validate().toStringAsFixed(2), color: primaryColor, textStyle: boldTextStyle(color: primaryColor, size: 20)),
//                       ],
//                     ),
//                     Text(
//                          "YourPlanValid" +
//                             " " +
//                             parseDocumentDate(DateTime.parse(userStore.subscriptionDetail.value!.subscriptionPlan!.subscriptionStartDate.validate())) +
//                             " ${ "To"} " +
//                             parseDocumentDate(DateTime.parse(userStore.subscriptionDetail.value!.subscriptionPlan!.subscriptionEndDate.validate())),
//                         style: primaryTextStyle(color: primaryColor, size: 12)),
//                     8.height,
//                     Container(child: htmlWidget(context, userStore.subscriptionDetail.value!.subscriptionPlan!.packageData!.description.validate(), textPrimaryColorGlobal, secondaryTextStyle())),
//                     16.height,
//                   ],
//                 ),
//               ),
//               24.height,
//               AppButton(
//                 text:  "CancelSubscription",
//                 color: primaryOpacity,
//                 textColor: primaryColor,
//                 onTap: () {
//                   controller.cancelPackage();
//                 },
//               ),
//             ],
//           ).paddingSymmetric(horizontal: 16),
//         )
//             : controller.mSubscriptionPlanList.isNotEmpty
//             ? AnimatedListView(
//           itemCount: controller.mSubscriptionPlanList.length,
//           padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
//           shrinkWrap: true,
//           controller: controller.scrollController,
//           physics: BouncingScrollPhysics(),
//           itemBuilder: (context, index) {
//             return Container(
//               padding: EdgeInsets.all(16),
//               margin: EdgeInsets.only(bottom: 16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(controller.mSubscriptionPlanList[index].packageName.validate(), style: boldTextStyle()).expand(),
//                       PriceWidget(
//                         price: controller.mSubscriptionPlanList[index].totalAmount.validate().toStringAsFixed(2),
//                         color: primaryColor,
//                         textStyle: boldTextStyle(),
//                       ),
//                     ],
//                   ),
//                   8.height,
//                   Text(controller.mSubscriptionPlanList[index].subscriptionStartDate.validate() + " " +  "To" + " " + controller.mSubscriptionPlanList[index].subscriptionEndDate.validate(), style: primaryTextStyle(color: Colors.grey)),
//                   16.height,
//                   Container(
//                     // decoration: boxDecorationWithRoundedCorners(border: controller.getBgColor(controller.mSubscriptionPlanList[index].status), borderRadius: BorderRadius.circular(8)),
//                     child: Text(controller.mSubscriptionPlanList[index].status.validate(), style: boldTextStyle(color: controller.getTextColor(controller.mSubscriptionPlanList[index].status))).paddingSymmetric(horizontal: 8),
//                   ),
//                   // TextButton(
//                   //   onPressed: () {
//                   //     // Add action for "View Details"
//                   //   },
//                   //   child: Text( ViewDetails, style: primaryTextStyle()),
//                   // ),
//                 ],
//               ),
//             );
//           },
//         )
//             : NoDataScreen();
//       }),
//     );
//   }
// }




