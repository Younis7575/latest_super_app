import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import 'package:fuodz/consulting/user/screens/event_detail_screen.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';

import 'package:fuodz/consulting/api_services/urls.dart';
import '../user/controllers/all_events_controller.dart';

class HomeUpcomingEventsListWidget extends StatefulWidget {
  const HomeUpcomingEventsListWidget({
    Key? key,
  }) : super(key: key);

  @override
  _HomeUpcomingEventsListWidgetState createState() =>
      _HomeUpcomingEventsListWidgetState();
}

class _HomeUpcomingEventsListWidgetState
    extends State<HomeUpcomingEventsListWidget> {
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
                ? AspectRatio(
                    aspectRatio: 3 / 1.8,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      itemCount: allEventsController
                          .getAllEventsModel.data!.data!.length,
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                      itemBuilder: (context, index) {
                        log("$mediaUrl${allEventsController.getAllEventsModel.data!.data![index].image}");
                        return GestureDetector(
                          onTap: () {
                            generalController.updateSelectedEventForView(
                                allEventsController
                                    .getAllEventsModel.data!.data![index]);
                            Get.put(() => AllEventsController());
                            Get.to(() => EventDetailScreen());
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              allEventsController.getAllEventsModel.data!
                                          .data![index].image !=
                                      null
                                  ? Image(
                                      image: NetworkImage(
                                          "$mediaUrl${allEventsController.getAllEventsModel.data!.data![index].image}"),
                                      height: 150,
                                    )
                                  : Image(
                                      image: const AssetImage(
                                          'assets/images/events-image-2.png'),
                                      height: 150,
                                    ),
                              SizedBox(height: 12),
                              SizedBox(
                                width: 140,
                                child: Text(
                                  allEventsController
                                      .getAllEventsModel.data!.data![index].name
                                      .toString(),
                                  style: AppTextStyle.head2TextStyle(context),
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                generalController.displayDateTime(
                                    allEventsController.getAllEventsModel.data!
                                        .data![index].startsAt
                                        .toString()),
                                style: AppTextStyle.head3TextStyle(context),
                              ),
                            ],
                          ),
                        );
                      },
                      separatorBuilder: (context, position) {
                        return SizedBox(width: 18);
                      },
                    ),
                  )
                : SizedBox(
                    child: Center(
                      child: Text(
                        "No Data Found",
                        style: AppTextStyle.head7TextStyle(context),
                      ),
                    ),
                  );
      });
    });
  }
}
