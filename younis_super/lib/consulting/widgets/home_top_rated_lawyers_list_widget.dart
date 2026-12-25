import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/consulting/api_services/urls.dart';
import 'package:fuodz/consulting/config/app_colors.dart';
import 'package:fuodz/consulting/user/screens/lawyer_profile_screen.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import 'package:fuodz/consulting/widgets/button_widget.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import '../config/app_text_styles.dart';
import '../user/controllers/all_lawyers_controller.dart';
import '../user/controllers/all_top_rated_lawyers_controller.dart';
import '../user/controllers/general_controller.dart';


class HomeTopRatedLawyersListWidget extends StatefulWidget {
  const HomeTopRatedLawyersListWidget({
    Key? key,
  }) : super(key: key);

  @override
  _HomeTopRatedLawyersListWidgetState createState() =>
      _HomeTopRatedLawyersListWidgetState();
}

class _HomeTopRatedLawyersListWidgetState
    extends State<HomeTopRatedLawyersListWidget> {
  final logic = Get.put(AllTopRatedLawyersController());
  final allLawyerslogic = Get.put(AllLawyersController());

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<AllTopRatedLawyersController>(
          builder: (allTopRatedLawyersController) {
        return !allTopRatedLawyersController.topRatedLawyersLoader
            ? Loader()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 3 / 1.26,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      itemCount: allTopRatedLawyersController
                          .getAllTopRatedLawyersModel.data!.length,
                      //  >=
                      //         3
                      //     ? 3
                      //     : allTopRatedLawyersController
                      //         .getAllTopRatedLawyersModel.data!.length,
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                      itemBuilder: (context, index) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            allTopRatedLawyersController
                                        .getAllTopRatedLawyersModel
                                        .data![index]
                                        .image
                                        ?.length !=
                                    null
                                ? Image(
                                    image: NetworkImage(
                                        "$mediaUrl${allTopRatedLawyersController.getAllTopRatedLawyersModel.data![index].image}"),
                                  )
                                : const Image(
                                    image: AssetImage(
                                        'assets/images/lawyer-image.png'),
                                  ),
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(14, 0, 14, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Text(
                                    // "Jhon Doe",
                                    allTopRatedLawyersController
                                        .getAllTopRatedLawyersModel
                                        .data![index]
                                        .name
                                        .toString(),
                                    textAlign: TextAlign.start,
                                    style: AppTextStyles.bodyTextStyle2,
                                  ),
                                  SizedBox(
                                    height: 10.h,
                                  ),
                                  SizedBox(
                                    height: 20,
                                    width: 120.0,
                                    child: ListView(
                                      shrinkWrap: true,
                                      scrollDirection: Axis.horizontal,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      children: List.generate(
                                          allTopRatedLawyersController
                                              .getAllTopRatedLawyersModel
                                              .data![index]
                                              .lawyerCategories!
                                              .length, (index1) {
                                        return Text(
                                          "${allTopRatedLawyersController.getAllTopRatedLawyersModel.data![index].lawyerCategories![index1].name} | ",
                                          textAlign: TextAlign.start,
                                          style: AppTextStyle.head7TextStyle(context),
                                        );
                                      }),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 10.h,
                                  ),
                                  SizedBox(
                                    width: 120.0,
                                    child: Text(
                                      allTopRatedLawyersController
                                                  .getAllTopRatedLawyersModel
                                                  .data![index]
                                                  .description !=
                                              null
                                          ? allTopRatedLawyersController
                                              .getAllTopRatedLawyersModel
                                              .data![index]
                                              .description
                                              .toString()
                                          : "",
                                      textAlign: TextAlign.start,
                                      softWrap: true,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                      style: AppTextStyle.head3TextStyle(context),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                        0, 12, 0, 8),
                                    child: ButtonWidgetOne(
                                      buttonText: 'Book Now',
                                      onTap: () {
                                        generalController
                                            .updateSelectedLawyerForView(
                                                allTopRatedLawyersController
                                                    .getAllTopRatedLawyersModel
                                                    .data![index]);
                        
                                        Get.put(() =>
                                                  GeneralController());
                                              Get.to(() =>
                                                  LawyerUserProfileScreen());
                                      },
                                      buttonTextStyle:
                                          AppTextStyles.buttonTextStyle6,
                                      borderRadius: 5,
                                      buttonColor: AppColors.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        );
                      },
                      separatorBuilder: (context, position) {
                        return SizedBox(width: 18.0);
                      },
                    ),
                  ),
                ],
              );
      });
    });
  }
}
