import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/user/screens/law_firm_profile_screen.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import 'package:fuodz/consulting/user/controllers/all_law_firms_controller.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../../widgets/appbar_widget.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/search_filter_widget.dart';

class LawFirmsScreen extends StatefulWidget {
  const LawFirmsScreen({super.key});

  @override
  State<LawFirmsScreen> createState() => _LawFirmsScreenState();
}

class _LawFirmsScreenState extends State<LawFirmsScreen> {
  final logic = Get.put(AllLawFirmsController());
  TextEditingController searchTextController = TextEditingController();
  @override
  void initState() {
    super.initState();
    // postMethod(
    //     context, '$getAllLawyers?page=1', null, false, getAllLawyersRepo);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<AllLawFirmsController>(
          builder: (allLawFirmsController) {
        return Scaffold(
          backgroundColor: PaintColor.bgColor,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: AppBarWidget(
              richTextSpan: TextSpan(
                text: 'Law Firms',
                style:
                    TextStyle(color: AppColor.shimmerBaseColor, fontSize: 14),
                children: <TextSpan>[],
              ),
              leadingIcon: Icons.arrow_left,
              leadingOnTap: () {
                Get.back();
              },
            ),
          ),
          body: !allLawFirmsController.allLawFirmsLoader
              ? Loader()
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 18),
                      SearchFilterWidget(
                        onSearchTap: () {},
                        controller: searchTextController,
                      ),
                      ...List.generate(
                          allLawFirmsController
                              .lawFirmsListForPagination.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.all(20),
                          child: CustomOutline(
                            child: Padding(
                              padding: const EdgeInsets.all(30),
                              child: Row(
                                children: [
                                  allLawFirmsController
                                              .lawFirmsListForPagination[index]
                                              .image
                                              ?.length !=
                                          null
                                      ? Image(
                                          image: NetworkImage(
                                              "$mediaUrl${allLawFirmsController.lawFirmsListForPagination[index].image}"),
                                          height: 110.h,
                                        )
                                      : Image(
                                          image: const AssetImage(
                                              'assets/images/lawyer-image.png'),
                                          height: 110.h,
                                        ),
                                  Expanded(
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.fromLTRB(12, 0, 6, 0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        // mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          Text(
                                              "${allLawFirmsController.lawFirmsListForPagination[index].name}",
                                              textAlign: TextAlign.start,
                                              style: TextStyle(
                                                color: PaintColor.textColor
                                              )),
                                          const SizedBox(
                                            height: 8,
                                          ),
                                          SizedBox(
                                            height: 20,
                                            child: ListView(
                                              shrinkWrap: true,
                                              scrollDirection: Axis.horizontal,
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              children: List.generate(
                                                allLawFirmsController
                                                    .lawFirmsListForPagination[
                                                        index]
                                                    .lawFirmCategories!
                                                    .length,
                                                (index1) {
                                                  return Text(
                                                      "${allLawFirmsController.lawFirmsListForPagination[index].lawFirmCategories![index1].name} | ",
                                                      textAlign: TextAlign.start,
                                                      style: TextStyle(
                                                        color: PaintColor.textColor
                                                      ));
                                                },
                                              ),
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          // const Text(
                                          //   'LLB | Master of Dispute Resolution | Master of Legal Studies | Master of Laws',
                                          //   textAlign: TextAlign.start,
                                          //   style: AppTextStyles.bodyTextStyle4,
                                          // ),
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                0, 14, 0, 0),
                                            child: Wrap(
                                              spacing: 10,
                                              runSpacing: 6,
                                              children: [
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    RatingBar.builder(
                                                      initialRating:
                                                          allLawFirmsController
                                                              .lawFirmsListForPagination[
                                                                  index]
                                                              .rating!
                                                              .toDouble(),
                                                      minRating: 1,
                                                      itemSize: 15.h,
                                                      direction: Axis.horizontal,
                                                      allowHalfRating: true,
                                                      itemCount: 5,
                                                      ignoreGestures: true,
                                                      itemPadding:
                                                          const EdgeInsets
                                                              .symmetric(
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
                                                        allLawFirmsController
                                                            .lawFirmsListForPagination[
                                                                index]
                                                            .rating
                                                            .toString(),
                                                        textAlign:
                                                            TextAlign.start,
                                                        style: TextStyle(
                                                          color:PaintColor.textColor
                                                        )),
                                                  ],
                                                ),
                                                Container(
                                                  width: 90,
                                                  height: 35,
                                                  child: ButtonWidgetOne(
                                                    buttonText: 'Profile',
                                                    onTap: () {
                                                      generalController
                                                          .updateSelectedLawFirmForView(
                                                              allLawFirmsController
                                                                      .lawFirmsListForPagination[
                                                                  index]);
                          
                                                      // Get.toNamed(
                                                      //   PageRoutes
                                                      //       .lawFirmProfileScreen,
                                                      // );
                                                      Get.put(() =>
                                                          GeneralController());
                                                      Get.to(() =>
                                                          LawFirmProfileScreen());
                                                    },
                                                    buttonTextStyle: TextStyle(
                                                        color: AppColor
                                                            .shimmerBaseColor),
                                                    borderRadius: 0,
                                                    buttonColor:
                                                        AppColor.primaryColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      SizedBox(
                        height: 30,
                      ),

                      // allLawFirmsController
                      //         .lawFirmsListForPagination.isNotEmpty
                      allLawFirmsController.lawFirmsListForPagination.length ==
                              allLawFirmsController
                                  .getAllLawFirmsModel.data!.data!.length
                          ? Container(
                              margin: const EdgeInsets.fromLTRB(0, 0, 0, 18),
                              width: MediaQuery.of(context).size.width * .35,
                              child: generalController
                                      .getPaginationProgressCheck
                                  ? Container(
                                      height: generalController
                                              .getPaginationProgressCheck
                                          ? 50.0
                                          : 0,
                                      color: Colors.transparent,
                                      child: const Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.primaryColor,
                                        ),
                                      ),
                                    )
                                  : ButtonWidgetOne(
                                      buttonText: 'Load More',
                                      onTap: () {
                                        allLawFirmsController
                                            .paginationDataLoad(context);
                                      },
                                      buttonTextStyle:
                                          AppTextStyle.head7TextStyle(context),
                                      borderRadius: 0,
                                      buttonColor: AppColors.primaryColor,
                                    ))
                          : const SizedBox(),
                    ],
                  ),
                ),
        );
      });
    });
  }
}
