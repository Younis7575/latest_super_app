
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/components/extension.dart';

import '../api_services/post_service.dart';
import '../api_services/urls.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import '../user/controllers/general_controller.dart';
import '../user/controllers/law_firm_reviews_controller.dart';
import '../user/repositories/law_firm_reviews_repo.dart';
import 'button_widget.dart';

class LawFirmReviewsListWidget extends StatefulWidget {
  final String lawFirmReviewsSlug;
  LawFirmReviewsListWidget({
    super.key,
    required this.lawFirmReviewsSlug,
  });

  @override
  State<LawFirmReviewsListWidget> createState() =>
      _LawFirmReviewsListWidgetState();
}

class _LawFirmReviewsListWidgetState extends State<LawFirmReviewsListWidget> {
  final logic = Get.put(LawFirmReviewsController());

  @override
  void initState() {
    super.initState();
    postMethod(context, '$getLawFirmReviews/${widget.lawFirmReviewsSlug}', null,
        false, getLawFirmReviewsRepo);
    print(
        "${logic.getLawFirmReviewsModel.data?.data!.length} lawyer reviews length");
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<LawFirmReviewsController>(
          builder: (lawyerReviewsController) {
        return Scaffold( 
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            child: !lawyerReviewsController.allLawFirmReviewsLoader
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(0, 18, 0, 0),
                    child: Loader())
                : Column(
                    children: [
                      const SizedBox(height: 18),
                      ...List.generate(
                          lawyerReviewsController.getLawFirmReviewsModel.data!
                              .data!.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.all(12),
                          child: CustomOutline(
                            // painter: RectangleCard(),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                // mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    lawyerReviewsController.getLawFirmReviewsModel
                                        .data!.data![index].customer!.name
                                        .toString()
                                        .capitalize!,
                                    textAlign: TextAlign.start,
                                   style: AppTextStyle.head7TextStyle(context),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Text(
                                    '${lawyerReviewsController.getLawFirmReviewsModel.data!.data![index].comment}',
                                    textAlign: TextAlign.start,
                                   style: AppTextStyle.head7TextStyle(context),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 10, 0, 0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            RatingBar.builder(
                                              initialRating:
                                                  lawyerReviewsController
                                                      .getLawFirmReviewsModel
                                                      .data!
                                                      .data![index]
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
                                              onRatingUpdate: (double value) {},
                                            ),
                                            SizedBox(width: 5.0),
                                            Text(
                                              // '4.5',
                                              // "${lawyerReviewsController.getLawFirmReviewsModel.data!.data![index].rating!}",
                                              generalController.displayDateTime(
                                                  lawyerReviewsController
                                                      .getLawFirmReviewsModel
                                                      .data!
                                                      .data![index]
                                                      .createdAt),
                                              textAlign: TextAlign.start,
                                              style: AppTextStyle.head7TextStyle(context),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      // allLawyersController
                      //         .lawyerListForPagination.isNotEmpty
                      lawyerReviewsController
                                  .lawyerReviewsListForPagination.length !=
                              lawyerReviewsController
                                  .getLawFirmReviewsModel.data!.data!.length
                          ? Center(
                              child: Container(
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
                                    : lawyerReviewsController
                                            .lawyerReviewsListForPagination
                                            .isNotEmpty
                                        ? ButtonWidgetOne(
                                            buttonText: 'Load More',
                                            onTap: () {
                                              lawyerReviewsController
                                                  .paginationDataLoad(context);
                                            },
                                            buttonTextStyle:
                                                 AppTextStyle.head7TextStyle(context),
                                            borderRadius: 0,
                                            buttonColor: Theme.of(context).primaryColor,
                                          )
                                        :   Center(
                                            child: Padding(
                                              padding: EdgeInsets.fromLTRB(
                                                  0, 50, 0, 0),
                                              child: Text(
                                                "No Reviews Found",
                                                style: AppTextStyle.head7TextStyle(context),
                                              ),
                                            ),
                                          ),
                              ),
                            )
                          : lawyerReviewsController
                                  .getLawFirmReviewsModel.data!.data!.isNotEmpty
                              ? const SizedBox()
                              : const Center(
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(0, 50, 0, 0),
                                    child: Text(
                                      "No Reviews Found",
                                      style: AppTextStyles.bodyTextStyle2,
                                    ),
                                  ),
                                ),
                    ],
                  ),
          ),
        );
      });
    });
  }
}
