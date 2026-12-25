import 'package:flutter/material.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import '../api_services/urls.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import '../user/controllers/all_events_controller.dart';
import '../user/controllers/general_controller.dart';
import '../user/routes.dart';

class HomeBuyServicesListWidget extends StatefulWidget {
  const HomeBuyServicesListWidget({
    Key? key,
  }) : super(key: key);

  @override
  _HomeBuyServicesListWidgetState createState() =>
      _HomeBuyServicesListWidgetState();
}

class _HomeBuyServicesListWidgetState extends State<HomeBuyServicesListWidget> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<AllEventsController>(builder: (allEventsController) {
        return !allEventsController.allEventsLoader
            ? Loader()
            : allEventsController.getAllEventsModel.data!.data!.isNotEmpty
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 3 / 1.74,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          shrinkWrap: true,
                          itemCount: allEventsController
                              .getAllEventsModel.data!.data!.length,
                          padding: EdgeInsets.fromLTRB(18.0, 0, 18.0, 0),
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () {
                                generalController.updateSelectedEventForView(
                                    allEventsController
                                        .getAllEventsModel.data!.data![index]);
                                Get.toNamed(PageRoutes.eventDetailScreen);
                              },
                              child: Container(
                                padding:
                                    EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 8.0),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppColors.primaryColor),
                                    borderRadius: BorderRadius.circular(18)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    allEventsController
                                                .getAllEventsModel
                                                .data!
                                                .data![index]
                                                .image
                                                .toString !=
                                            'null'
                                        ? Image(
                                            image: NetworkImage(
                                                "$mediaUrl${allEventsController.getAllEventsModel.data!.data![index].image}"),
                                            height: 150.h,
                                          )
                                        : Icon(Icons.event),
                                    const SizedBox(height: 12),
                                    Text(
                                      // allEventsController
                                      //     .getAllEventsModel.data!.data![index].name
                                      //     .toString(),
                                      "Legal Consultation",
                                      style: AppTextStyles.bodyTextStyle2,
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          "Start from \$10",
                                          style: AppTextStyles.bodyTextStyle3,
                                        ),
                                        SizedBox(width: 8.0),
                                        Container(
                                          decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: AppColors.primaryColor,
                                                  width: 2)),
                                          child: Icon(Icons.arrow_right)
                                        ),
                                      ],
                                    ),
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
                    ],
                  )
                : const SizedBox(
                    child: Center(
                      child: Text(
                        "No Data Found",
                        style: AppTextStyles.bodyTextStyle2,
                      ),
                    ),
                  );
      });
    });
  }
}
