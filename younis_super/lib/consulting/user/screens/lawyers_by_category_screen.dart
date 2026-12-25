import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/user/controllers/lawyer_appointment_types_controller.dart';
import 'package:fuodz/consulting/user/screens/lawyer_profile_screen.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import '../../api_services/post_service.dart';
import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../controllers/lawyers_by_category_controller.dart';
import '../repositories/lawyers_by_category_repo.dart';
import '../../widgets/button_widget.dart';

class LawyersByCategoryScreen extends StatefulWidget {
  final String categorySlug, categoryName;

  LawyersByCategoryScreen({
    required this.categorySlug,
    required this.categoryName,
    super.key,
  });

  @override
  State<LawyersByCategoryScreen> createState() =>
      _LawyersByCategoryScreenState();
}

class _LawyersByCategoryScreenState extends State<LawyersByCategoryScreen> {
  final logic = Get.put(LawyersByCategoryController());
  TextEditingController searchTextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    postMethod(context, '$getLawyersByCategory${widget.categorySlug}', null,
        false, getLawyersByCategoryRepo);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<LawyersByCategoryController>(
          builder: (lawyersByCategoryController) {
        return Scaffold(
          backgroundColor: PaintColor.bgColor,
          appBar: AppBar(
              backgroundColor:PaintColor.appBarColor,
              title: Text(
                widget.categoryName.toString(),
                style: TextStyle(
                  color: PaintColor.textColor,
                ),
              )),
          body: SingleChildScrollView(
            child: !lawyersByCategoryController.lawyersByCategoryLoader
                ? Loader()
                : Column(
                    children: [
                      const SizedBox(height: 18),
                      ...List.generate(
                          lawyersByCategoryController
                              .getAllLawyersModel.data!.data!.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: CutCard(
                            painter: CustomLawyerCard(),
                            child: Padding(
                              padding: const EdgeInsets.all(30),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.fromLTRB(12, 0, 6, 0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          Text(
                                            "${lawyersByCategoryController.getAllLawyersModel.data!.data![index].name}",
                                            textAlign: TextAlign.start,
                                            style: TextStyle(
                                              color: PaintColor.textColor,
                                            ),
                                          ),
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
                                                lawyersByCategoryController
                                                    .getAllLawyersModel
                                                    .data!
                                                    .data![index]
                                                    .lawyerCategories!
                                                    .length,
                                                (index1) {
                                                  return Text(
                                                    "${lawyersByCategoryController.getAllLawyersModel.data!.data![index].lawyerCategories![index1].name} | ",
                                                    textAlign: TextAlign.start,
                                                    style: TextStyle(
                                                      color: PaintColor.textColor,
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          Text(
                                            'LLB | Master of Dispute Resolution | Master of Legal Studies | Master of Laws',
                                            textAlign: TextAlign.start,
                                            style: TextStyle(
                                              color: PaintColor.textColor,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                0, 14, 0, 0),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    RatingBar.builder(
                                                      initialRating:
                                                          lawyersByCategoryController
                                                              .lawyerListForPagination[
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
                                                      lawyersByCategoryController
                                                          .lawyerListForPagination[
                                                              index]
                                                          .rating
                                                          .toString(),
                                                      textAlign: TextAlign.start,
                                                      style: TextStyle(
                                                        color:PaintColor.textColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Container(
                                                  width: 100,
                                                  height: 35,
                                                  child: ButtonWidgetOne(
                                                    buttonText: 'Profile',
                                                    onTap: () {
                                                      generalController
                                                          .updateSelectedLawyerForView(
                                                              lawyersByCategoryController
                                                                      .lawyerListForPagination[
                                                                  index]);
                          
                                                      // Get.toNamed(PageRoutes
                                                      //     .lawyerProfileScreen);
                                                      Get.put(
                                                          LawyerAppointmentTypesController());
                                                      Get.to(
                                                          LawyerUserProfileScreen());
                                                    },
                                                    buttonTextStyle: AppTextStyles
                                                        .buttonTextStyle2,
                                                    borderRadius: 5,
                                                    buttonColor:
                                                        AppColors.secondaryColor,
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
                      lawyersByCategoryController
                                  .lawyerListForPagination.length ==
                              lawyersByCategoryController
                                  .getAllLawyersModel.data!.data!.length
                          ? Container(
                              margin: const EdgeInsets.fromLTRB(0, 0, 0, 18),
                              width: MediaQuery.of(context).size.width * .35,
                              child:
                                  generalController.getPaginationProgressCheck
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
                                      : Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: ButtonWidgetOne(
                                            buttonText: 'Load More',
                                            onTap: () {
                                              lawyersByCategoryController
                                                  .paginationDataLoad(context);
                                            },
                                            buttonTextStyle:
                                                AppTextStyles.buttonTextStyle7,
                                            borderRadius: 5,
                                            buttonColor: AppColors.primaryColor,
                                          ),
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
