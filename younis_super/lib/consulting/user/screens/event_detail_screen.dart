import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';

import 'package:get/get.dart';

import 'package:fuodz/betting/app/components/extension.dart';

import '../../api_services/urls.dart';

import '../controllers/all_events_controller.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../../widgets/appbar_widget.dart';

// ignore: must_be_immutable
class EventDetailScreen extends StatelessWidget {
  EventDetailScreen({super.key});
  final logic = Get.put(AllEventsController());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(
      builder: (generalController) {
        return GetBuilder<AllEventsController>(
          builder: (allEventsController) {
            return Scaffold( 
              appBar: PreferredSize(
                preferredSize: const Size.fromHeight(56),
                child: AppBarWidget(
                   leadingIcon: Icons.arrow_left,
                  leadingOnTap: () {
                    Get.back();
                  },
                  richTextSpan:   TextSpan(
                    text: 'Event Detail',
                    style: TextStyle(color: AppColor.shimmerBaseColor,fontSize: 14),
                    children: <TextSpan>[],
                  ),
                ),
              ),
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      generalController.selectedEventForView.image
                                  ?.length.toString !=
                              'null'
                          ? Image(
                              image: NetworkImage(
                                  "$mediaUrl${generalController.selectedEventForView.image}"),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 200.h,
                            )
                          : Image(
                              image: const AssetImage(
                                  "assets/images/events-image-2.png"),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height:
                                  MediaQuery.of(context).size.height * 0.25,
                            ),
                      const SizedBox(height: 18),
                      Text(
                        // "Blog post title here Lorum Ipsum Dollar sit emit",
                        "${generalController.selectedEventForView.name}",
                        style: AppTextStyle.head7TextStyle(context),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        // "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nullam vitae arcu ac elit dapibus pharetra. Aliquam magna elit, porttitor a elementum Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nullam vitae arcu ac elit dapibus pharetra. Aliquam magna elit, porttitor a elementum Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nullam vitae arcu ac elit dapibus pharetra. Aliquam magna elit, porttitor a elementum Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nullam vitae arcu ac elit dapibus pharetra. Aliquam magna elit, porttitor a elementum",
                        "${generalController.selectedEventForView.description}",
                        style: AppTextStyle.head3TextStyle(context),
                      ),
                      SizedBox(height: 18.0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor, 
                              ),
                              child: Column(
                                children: [
                                    Text(
                                    "Event Starts",
                                   style: AppTextStyle.head7TextStyle(context),
                                  ),
                                  SizedBox(height: 4.0),
                                  Text(
                                    "${DateTime.parse("${generalController.selectedEventForView.startsAt}").day}-${DateTime.parse("${generalController.selectedEventForView.startsAt}").month}-${DateTime.parse("${generalController.selectedEventForView.startsAt}").year}",
                                    style: AppTextStyle.head3TextStyle(context),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 18.0),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor, 
                              ),
                              child: Column(
                                children: [
                                    Text(
                                    "Event Ends",
                                    style: AppTextStyle.head7TextStyle(context),
                                  ),
                                  SizedBox(height: 4.0),
                                  Text(
                                    "${DateTime.parse("${generalController.selectedEventForView.endsAt}").day}-${DateTime.parse("${generalController.selectedEventForView.endsAt}").month}-${DateTime.parse("${generalController.selectedEventForView.endsAt}").year}",
                                    style: AppTextStyle.head3TextStyle(context),
                                  ),
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 18.0),
                        Text(
                        "Organized By:",
                       style: AppTextStyle.head7TextStyle(context),
                      ),
                      SizedBox(height: 8.0),
                      Text(
                        "${generalController.selectedEventForView.lawyerName}",
                        style: AppTextStyle.head1TextStyle(context),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
