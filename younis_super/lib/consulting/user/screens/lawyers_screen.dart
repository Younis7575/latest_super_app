import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart'; 
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:fuodz/consulting/user/controllers/lawyer_book_appointment_controller.dart';
import 'package:fuodz/consulting/user/screens/lawyer_profile_screen.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import '../../config/app_colors.dart';
import '../controllers/all_lawyers_controller.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../../widgets/button_widget.dart';

class LawyersScreen extends StatefulWidget {
  const LawyersScreen({super.key});

  @override
  State<LawyersScreen> createState() => _LawyersScreenState();
}

class _LawyersScreenState extends State<LawyersScreen> {
  // final logic = Get.put(AllLawyersController());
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
      return GetBuilder<AllLawyersController>(builder: (allLawyersController) {
        return !allLawyersController.allLawyersLoader
            ? Loader()
            : Scaffold(
              backgroundColor: PaintColor.bgColor,
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 18),
                      ...List.generate(
                          allLawyersController.lawyerListForPagination.length,
                          (index) {
                        return Padding(
                          padding: const EdgeInsets.all(12),
                          child: CutCard(
                            painter: CustomLawyerCard(),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                              margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.zero,
                              ),
                              child: Row(
                                // mainAxisSize: MainAxisSize.min,
                                children: [
                                  allLawyersController.lawyerListForPagination[index]
                                              .image
                                              ?.length !=
                                          null
                                      ? Image.network(
                                          '${Api.webURL}/assets/uploads/lawyer/image//' +
                                              '${allLawyersController.lawyerListForPagination[index].image}',
                                          width: 100,
                                          height: 150,
                                        )
                                      : Image(
                                          image: const AssetImage(
                                              'assets/images/lawyer-image.png'),
                                          height: 110,
                                        ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(12, 0, 6, 0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        // mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          Text(
                                              "${allLawyersController.lawyerListForPagination[index].name}",
                                              textAlign: TextAlign.start,
                                              style: TextStyle(
                                                  color:  PaintColor.textColor,)),
                                          const SizedBox(
                                            height: 8,
                                          ),
                                          SizedBox(
                                            height: 40,
                                            child: ListView(
                                              shrinkWrap: true,
                                              scrollDirection: Axis.horizontal,
                                              physics: const NeverScrollableScrollPhysics(),
                                              children: List.generate(
                                                allLawyersController
                                                    .lawyerListForPagination[
                                                        index]
                                                    .lawyerCategories!
                                                    .length,
                                                (index1) {
                                                  return Text(
                                                      "${allLawyersController.lawyerListForPagination[index].lawyerCategories![index1].name} | ",
                                                      textAlign:
                                                          TextAlign.start,
                                                      style: TextStyle(
                                                         color: PaintColor.textColor));
                                                },
                                              ),
                                            ),
                                          ),
                                          // const SizedBox(
                                          //   height: 10,
                                          // ),
                                          Text(
                                              'LLB | Master of Dispute Resolution | Master of Legal Studies | Master of Laws',
                                              textAlign: TextAlign.start,
                                              style: TextStyle(
                                                  color: PaintColor.textColor)),
                                          Row(
                                            children: [
                                              Row(
                                                children: [
                                                  RatingBar.builder(
                                                    initialRating:
                                                        allLawyersController
                                                            .lawyerListForPagination[
                                                                index]
                                                            .rating!
                                                            .toDouble(),
                                                    minRating: 1,
                                                    itemSize: 15,
                                                    direction: Axis.horizontal,
                                                    allowHalfRating: true,
                                                    itemCount: 5,
                                                    ignoreGestures: true,
                                                    itemPadding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 0.0),
                                                    itemBuilder: (context, _) =>
                                                        Icon(
                                                      Icons.star,
                                                    color: PaintColor.iconColor2
                                                    ),
                                                    onRatingUpdate:
                                                        (double value) {},
                                                  ),
                                                  SizedBox(width: 5),
                                                  // Text(
                                                  //     // '4.5',
                                                  //     allLawyersController
                                                  //         .lawyerListForPagination[
                                                  //             index]
                                                  //         .rating
                                                  //         .toString(),
                                                  //     textAlign:
                                                  //         TextAlign.start,
                                                  //     style: TextStyle(
                                                  //         color: PaintColor.textColor
                                                  //            )),
                                                ],
                                              ),
                                              Container(
                                                width: 90,
                                                height: 35,
                                                child: ButtonWidgetOne(
                                                  buttonText: 'Profile',
                                                  onTap: () {
                                                    generalController
                                                        .updateSelectedLawyerForView(
                                                            allLawyersController
                                                                    .lawyerListForPagination[
                                                                index]);

                                                    Get.put(() => LawyerAppointmentScheduleController());
                                                    Get.to(() => LawyerUserProfileScreen());
                                                  },
                                                  buttonTextStyle: TextStyle(
                                                      color: AppColor
                                                          .primaryColor),
                                                  borderRadius: 0,
                                                  buttonColor:
                                                      AppColor.primaryColor,
                                                ),
                                              ),
                                            ],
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

                      // allLawyersControllerFF
                      //         .lawyerListForPagination.isNotEmpty
                      allLawyersController.lawyerListForPagination.length == allLawyersController.getAllLawyersModel.data!.data!.length
                          ? Container(
                              margin: const EdgeInsets.fromLTRB(0, 0, 0, 18),
                              width: MediaQuery.of(context).size.width * .35,
                              child: generalController.getPaginationProgressCheck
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
                                            allLawyersController
                                                .paginationDataLoad(context);
                                          },
                                          buttonTextStyle: TextStyle(
                                              color: AppColor.shimmerBaseColor),
                                          borderRadius: 0,
                                          buttonColor:
                                              Theme.of(context).primaryColor,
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
