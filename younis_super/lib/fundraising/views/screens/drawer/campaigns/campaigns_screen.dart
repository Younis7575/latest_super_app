// // ignore_for_file: must_be_immutable
// import 'package:fuodz/fundraising/backend/utils/custom_loading_api.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/fundraising/controller/dashboard/dashbaord_controller.dart';
// import 'package:fuodz/fundraising/controller/drawer/campagin_controller.dart';
// import 'package:fuodz/fundraising/routes/routes.dart';
// import 'package:fuodz/fundraising/utils/custom_color.dart';
// import 'package:fuodz/fundraising/utils/strings.dart';
// import 'package:fuodz/fundraising/widgets/dashboard/donate_card_widget.dart';
// import 'package:fuodz/fundraising/widgets/others/custom_appbar.dart';

// class CampaignsScreen extends StatelessWidget {
//   CampaignsScreen({Key? key}) : super(key: key);
//   final controller = Get.put(CampaignController());
//   final idController = Get.put(FundraisingDashboardController());
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: CustomColor.primaryBackgroundColor,
//       appBar: CustomAppBar(centerTitle: true, Strings.campaigns),
//       body: Obx(
//         () => controller.isLoading ? CustomLoadingAPI() : _bodyWidget(context),
//       ),
//     );
//   }

//   _bodyWidget(BuildContext context) {
//     return _campaignsWidget(context);
//   }

//   _campaignsWidget(BuildContext context) {
//     var data = controller.campaignModel.data.campaigns;
//     var imgPath = controller.campaignModel.data.imagePath;

//     return ListView.builder(
//       physics: const BouncingScrollPhysics(),
//       itemCount: data.length,
//       itemBuilder: (BuildContext context, int index) {
//         return DonateCardWidget(
//           onPressed: () {
//             idController.id.value = data[index].id.toString();
//             Get.toNamed(Routes.donateNowScreen);
//             print(idController.id.value);
//           },
//           onTap: () {
//             idController.id.value = data[index].id.toString();
//             Get.toNamed(Routes.campaignsDetailsScreen);
//             print(idController.id.value);
//           },
//           img:
//               "https://sohag.appdevs.net/fuodz/fundraising/$imgPath/${data[index].image}",
//           tag: Strings.life,
//           title: data[index].title,
//           subTitle: data[index].desc.substring(0, 60) + '...',
//           goal: double.parse(
//             data[index].ourGoal,
//           ),
//           raised: double.parse(
//             data[index].raised,
//           ),
//         );
//       },
//     );
//   }
// }
