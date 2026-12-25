import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/consulting/lawyer/controllers/all_blogs_controller.dart';
import 'package:fuodz/consulting/lawyer/screens/blog_detail_screen.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../controllers/all_events_controller.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../../widgets/appbar_widget.dart';
import '../../widgets/button_widget.dart';



class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => EventsScreenState();
}

class EventsScreenState extends State<EventsScreen> {
  final logic = Get.put(AllEventsController());
  // final List numbers = List.generate(30, (index) => "Item $index");

  @override
  void initState() {
    super.initState();
    // postMethod(context, '$getAllEvents?page=1', null, false, getAllEventsRepo);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<AllEventsController>(builder: (allEventsController) {
        return Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: AppBarWidget(
               leadingIcon: Icons.arrow_left,
              leadingOnTap: () {
                Get.back();
              },
              richTextSpan: const TextSpan(
                text: 'Events',
                style: AppTextStyles.appbarTextStyle2,
                children: <TextSpan>[],
              ),
            ),
          ),
          body: !allEventsController.allEventsLoader
              ? const Loader()
              : SingleChildScrollView(
                  child: Container(
                    child: Column(
                      children: [
                        GridView.count(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                          crossAxisCount: 2,
                          crossAxisSpacing: 18.0,
                          mainAxisSpacing: 12.0,
                          childAspectRatio: 0.7,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: List.generate(
                            allEventsController.eventsListForPagination.length,
                            (index) {
                              return InkWell(
                                onTap: () {
                                  allEventsController
                                      .updateSelectedEventForView(
                                          allEventsController
                                              .eventsListForPagination[index]);

                                  Get.put(() => AllBlogsController());
                                  Get.to(() => BlogDetailScreen());
                                },
                                child: Container(
                                  color: Theme.of(context).cardColor,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Center(
                                        child: allEventsController
                                                    .eventsListForPagination[
                                                        index]
                                                    .image
                                                    ?.length
                                                    .toString !=
                                                'null'
                                            ? Image(
                                                image: NetworkImage(
                                                    "$mediaUrl${allEventsController.eventsListForPagination[index].image}"),
                                                fit: BoxFit.cover,
                                                height: 160.h,
                                                width: 160.0,
                                              )
                                            : Image(
                                                image: const AssetImage(
                                                    'assets/images/events-image-2.png'),
                                                height: 110.h,
                                              ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        // "Blog post title here",
                                        "${allEventsController.eventsListForPagination[index].name}",
                                        textAlign: TextAlign.start,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyle.head7TextStyle(
                                            context),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        // "Lawyer Name",
                                        "${allEventsController.eventsListForPagination[index].lawyerName}",
                                        textAlign: TextAlign.start,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyle.head7TextStyle(
                                            context),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        // "25th March, 2023",
                                        "${allEventsController.eventsListForPagination[index].createdAt?.split(",").first}",
                                        textAlign: TextAlign.start,
                                        style: AppTextStyle.head3TextStyle(
                                            context),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        allEventsController.eventsListForPagination.length ==
                                    allEventsController
                                        .getAllEventsModel.data!.data!.length &&
                                allEventsController.getAllEventsModel.data!
                                        .meta!.currentPage !=
                                    allEventsController
                                        .getAllEventsModel.data!.meta!.lastPage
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
                                        : ButtonWidgetOne(
                                            buttonText: 'Load More',
                                            onTap: () {
                                              allEventsController
                                                  .paginationDataLoad(context);
                                            },
                                            buttonTextStyle:
                                                AppTextStyle.head7TextStyle(
                                                    context),
                                            borderRadius: 0,
                                            buttonColor: AppColors.primaryColor,
                                          ))
                            : const SizedBox(),
                      ],
                    ),
                  ),
                ),
        );
      });
    });
  }
}
