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
import '../user/controllers/all_featured_lawyers_controller.dart';
import '../user/controllers/all_lawyers_controller.dart';
import '../user/controllers/general_controller.dart';


class HomeFeaturedLawyersListWidget extends StatefulWidget {
  const HomeFeaturedLawyersListWidget({
    Key? key,
  }) : super(key: key);

  @override
  _HomeFeaturedLawyersListWidgetState createState() =>
      _HomeFeaturedLawyersListWidgetState();
}

class _HomeFeaturedLawyersListWidgetState
    extends State<HomeFeaturedLawyersListWidget> {
  final logic = Get.put(AllFeaturedLawyersController());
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
      return GetBuilder<AllFeaturedLawyersController>(
          builder: (allFeaturedLawyersController) {
        return !allFeaturedLawyersController.featuredLawyersLoader
            ? Loader()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 3 / 1.26,
                    child: SizedBox.expand(
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: allFeaturedLawyersController
                            .getAllFeaturedLawyersModel.data!.length,
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                        itemBuilder: (context, index) {
                          return Container(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.zero,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                allFeaturedLawyersController
                                            .getAllFeaturedLawyersModel
                                            .data![index]
                                            .image
                                            ?.length !=
                                        null
                                    ? Image(
                                        image: NetworkImage(
                                            "$mediaUrl${allFeaturedLawyersController.getAllFeaturedLawyersModel.data![index].image}"),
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
                                        allFeaturedLawyersController
                                            .getAllFeaturedLawyersModel
                                            .data![index]
                                            .name
                                            .toString(),
                                        textAlign: TextAlign.start,
                                        style: AppTextStyle.head7TextStyle(context),
                                      ),
                                      const SizedBox(
                                        height: 10,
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
                                              allFeaturedLawyersController
                                                  .getAllFeaturedLawyersModel
                                                  .data![index]
                                                  .lawyerCategories!
                                                  .length, (index1) {
                                            return Text(
                                              "${allFeaturedLawyersController.getAllFeaturedLawyersModel.data![index].lawyerCategories![index1].name} | ",
                                              textAlign: TextAlign.start,
                                              style: AppTextStyle.head3TextStyle(context),
                                            );
                                          }),
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      SizedBox(
                                        width: 120.0,
                                        child: Text(
                                          allFeaturedLawyersController
                                                      .getAllFeaturedLawyersModel
                                                      .data![index]
                                                      .description !=
                                                  null
                                              ? allFeaturedLawyersController
                                                  .getAllFeaturedLawyersModel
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
                                                    allFeaturedLawyersController
                                                        .getAllFeaturedLawyersModel
                                                        .data![index]);
                      
                                            Get.put(() =>
                                                      GeneralController());
                                                  Get.to(() =>
                                                      LawyerUserProfileScreen());
                                          },
                                          buttonTextStyle:
                                              AppTextStyles.buttonTextStyle6,
                                          borderRadius: 0,
                                          buttonColor: AppColors.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          );
                        },
                        separatorBuilder: (context, position) {
                          return const SizedBox(width: 18);
                        },
                      ),
                    ),
                  ),
                ],
              );
      });
    });
  }
}
