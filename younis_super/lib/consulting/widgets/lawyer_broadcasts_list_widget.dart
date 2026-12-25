import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import '../api_services/post_service.dart';
import '../api_services/urls.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import '../user/controllers/general_controller.dart';
import '../user/controllers/lawyer_broadcasts_controller.dart';
import '../user/repositories/lawyer_broadcasts_repo.dart';
import 'button_widget.dart';

class LawyerBroadcastsListWidget extends StatefulWidget {
  final String lawyerBroadcastsSlug;
  LawyerBroadcastsListWidget({
    super.key,
    required this.lawyerBroadcastsSlug,
  });

  @override
  State<LawyerBroadcastsListWidget> createState() =>
      _LawyerBroadcastsListWidgetState();
}

class _LawyerBroadcastsListWidgetState
    extends State<LawyerBroadcastsListWidget> {
  final logic = Get.put(LawyerBroadcastsController());

  @override
  void initState() {
    super.initState();
    postMethod(context, '$getLawyerBroadcasts/${widget.lawyerBroadcastsSlug}',
        null, false, getLawyerBroadcastsRepo);
    print(
        "${logic.getLawyerBroadcastsModel.data?.data!.length} lawyer Broadcasts length");
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<LawyerBroadcastsController>(
          builder: (lawyerBroadcastsController) {
        return Scaffold( 
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            child: !lawyerBroadcastsController.allLawyerBroadcastsLoader
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(0, 18, 0, 0),
                    child: Loader())
                : Column(
                    children: [
                      const SizedBox(height: 18),
                      ...List.generate(
                          lawyerBroadcastsController.getLawyerBroadcastsModel
                              .data!.data!.length, (index) {
                        return Container(
                          padding: const EdgeInsets.fromLTRB(8, 14, 8, 14),
                          margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor, 
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 6, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              // mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "${lawyerBroadcastsController.getLawyerBroadcastsModel.data!.data![index].name}",
                                  textAlign: TextAlign.start,
                                 style: AppTextStyle.head7TextStyle(context),
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                Text(
                                  '${lawyerBroadcastsController.getLawyerBroadcastsModel.data!.data![index].description}',
                                  textAlign: TextAlign.start,
                                  style: AppTextStyle.head3TextStyle(context),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      // allLawyersController
                      //         .lawyerListForPagination.isNotEmpty
                      lawyerBroadcastsController
                                  .lawyerBroadcastsListForPagination.length !=
                              lawyerBroadcastsController
                                  .getLawyerBroadcastsModel.data!.data!.length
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
                                    : lawyerBroadcastsController
                                            .lawyerBroadcastsListForPagination
                                            .isNotEmpty
                                        ? ButtonWidgetOne(
                                            buttonText: 'Load More',
                                            onTap: () {
                                              lawyerBroadcastsController
                                                  .paginationDataLoad(context);
                                            },
                                            buttonTextStyle:TextStyle(color: AppColor.shimmerBaseColor,fontSize: 12),
                                            borderRadius: 5,
                                            buttonColor: Theme.of(context).primaryColor,
                                          )
                                        :  Center(
                                            child: Padding(
                                              padding: EdgeInsets.fromLTRB(
                                                  0, 50, 0, 0),
                                              child: Text(
                                                "No Broadcasts Found",
                                                style: AppTextStyle.head7TextStyle(context),
                                              ),
                                            ),
                                          ),
                              ),
                            )
                          : lawyerBroadcastsController.getLawyerBroadcastsModel
                                  .data!.data!.isNotEmpty
                              ? const SizedBox()
                              : const Center(
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(0, 50, 0, 0),
                                    child: Text(
                                      "No Broadcasts Found",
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
