import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/language_card.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/consulting/config/app_colors.dart';
import 'package:fuodz/consulting/user/screens/lawyer_profile_screen.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import 'package:fuodz/consulting/widgets/button_widget.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import '../config/app_text_styles.dart';
import '../user/controllers/all_lawyers_controller.dart';
import '../user/controllers/general_controller.dart';

class HomeAllLawyersListWidget extends StatefulWidget {
  const HomeAllLawyersListWidget({
    Key? key,
  }) : super(key: key);

  @override
  _HomeAllLawyersListWidgetState createState() =>
      _HomeAllLawyersListWidgetState();
}

class _HomeAllLawyersListWidgetState extends State<HomeAllLawyersListWidget> {
  final logic = Get.put(AllLawyersController());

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
      return GetBuilder<AllLawyersController>(builder: (allLawyersController) {
        return !allLawyersController.allLawyersLoader
            ? Loader()
            : allLawyersController.getAllLawyersModel.data!.data!.isNotEmpty
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 3 / 1.26,
                        child: SizedBox.expand(
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: allLawyersController
                                .getAllLawyersModel.data!.data!.length,
                            padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                            itemBuilder: (context, index) {
                              return CutCard(
                                painter: RectangleCard(), 
                                child: Container(
                                  width: 250,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [ 
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            14, 0, 14, 0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              height: 10.h,
                                            ),
                                            Text(
                                              // "Jhon Doe",
                                              allLawyersController
                                                  .getAllLawyersModel
                                                  .data!
                                                  .data![index]
                                                  .name
                                                  .toString(),
                                              textAlign: TextAlign.start,
                                              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color)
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
                                                    allLawyersController
                                                        .getAllLawyersModel
                                                        .data!
                                                        .data![index]
                                                        .lawyerCategories!
                                                        .length, (index1) {
                                                  return Text(
                                                    "${allLawyersController.getAllLawyersModel.data!.data![index].lawyerCategories![index1].name} | ",
                                                    textAlign: TextAlign.start,
                                                    style: TextStyle(color: Theme.of(context).textTheme. bodySmall!.color)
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
                                                allLawyersController
                                                            .getAllLawyersModel
                                                            .data!
                                                            .data![index]
                                                            .description !=
                                                        null
                                                    ? allLawyersController
                                                        .getAllLawyersModel
                                                        .data!
                                                        .data![index]
                                                        .description
                                                        .toString()
                                                    : "",
                                                textAlign: TextAlign.start,
                                                softWrap: true,
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 2,
                                                style: TextStyle(color: Theme.of(context).textTheme. bodySmall!.color)
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.fromLTRB(
                                                  0, 12, 0, 8),
                                              child: Container(
                                                width: 80,
                                                height: 35,
                                                child: ButtonWidgetOne(
                                                  buttonText: 'Book Now',
                                                  onTap: () {
                                                    generalController
                                                        .updateSelectedLawyerForView(
                                                            allLawyersController
                                                                .getAllLawyersModel
                                                                .data!
                                                                .data![index]);
                                                    Get.put(
                                                        () => GeneralController());
                                                    Get.to(() =>
                                                        LawyerUserProfileScreen());
                                                  },
                                                  buttonTextStyle: AppTextStyles
                                                      .buttonTextStyle6,
                                                  borderRadius: 5,
                                                  buttonColor:
                                                      AppColor.primaryColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                            separatorBuilder: (context, position) {
                              return SizedBox(width: 18);
                            },
                          ),
                        ),
                      ),
                    ],
                  )
                :   SizedBox(
                    child: Center(
                      child: Text(
                        "No Data Found",
                         style: TextStyle(color: Theme.of(context).textTheme. bodySmall!.color)
                      ),
                    ),
                  );
      });
    });
  }
}
