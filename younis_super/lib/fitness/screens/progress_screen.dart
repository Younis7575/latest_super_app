
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/fitness_controller/ProgressController.dart';
import 'package:fuodz/fitness/components/bmi_component.dart';
import 'package:fuodz/fitness/components/step_count_component.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/models/graph_response.dart';
import 'package:fuodz/fitness/screens/progress_detail_screen.dart';
import 'package:fuodz/fitness/components/horizontal_bar_chart.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';
import 'package:get/get.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';


class ProgressScreen extends StatelessWidget {
  static String tag = '/ProgressScreen';
  final ProgressController controller = Get.put(ProgressController());

  Widget mHeading(String? value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(value!, style: boldTextStyle()),
        Icon(Icons.keyboard_arrow_right, color: primaryColor),
      ],
    ).paddingSymmetric(horizontal: 16, vertical: 8);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      appBar: appBarWidget(
        'Report',
        showBack: false,
        color: Get.isDarkMode ? scaffoldColorDark : Colors.white,
        context: context,
        titleSpacing: 16,
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StepCountComponent().expand(),
                SizedBox(width: 16),
                BMIComponent().expand(),
              ],
            ).paddingSymmetric(horizontal: 16),
            SizedBox(height: 16),

            // Weight Progress Section
            Obx(() {
              return controller.isWeight.value
                  ? FutureBuilder(
                future: getProgressApi(METRICS_WEIGHT),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return buildLoadingPlaceholder(); // Loading state
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}'); // Error handling
                  } else if (snapshot.hasData) {
                    // Assuming snapshot.data is a Map<String, dynamic> containing the list of data
                    Map<String, dynamic> response = snapshot.data as Map<String, dynamic>;
                    List<GraphModel> graphData = (response['data'] as List<dynamic>)
                        .map((item) => GraphModel.fromJson(item))
                        .toList();

                    return buildProgressContainer(
                      context,
                      'Weight',
                      graphData, // Pass the mapped list of GraphModel
                      METRICS_WEIGHT,
                      METRICS_WEIGHT_UNIT,
                    );
                  }
                  return Text('No data available'); // Fallback if no data
                },
              )
                  : SizedBox();
            }),

            // Heart Rate Progress Section
            Obx(() {
              return controller.isHeartRate.value
                  ? FutureBuilder(
                future: getProgressApi(METRICS_HEART_RATE),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return buildLoadingPlaceholder(); // Loading state
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}'); // Error handling
                  } else if (snapshot.hasData) {
                    Map<String, dynamic> response = snapshot.data as Map<String, dynamic>;
                    List<GraphModel> graphData = (response['data'] as List<dynamic>)
                        .map((item) => GraphModel.fromJson(item))
                        .toList();

                    return buildProgressContainer(
                      context,
                      'Heart Rate',
                      graphData, 
                      METRICS_HEART_RATE,
                      METRICS_HEART_UNIT,
                    );
                  }
                  return Text('No data available'); // Fallback if no data
                },
              )
                  : SizedBox();
            }),

            // Push Up Progress Section
            Obx(() {
              return controller.isPush.value
                  ? FutureBuilder(
                future: getProgressApi(PUSH_UP_MIN),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return buildLoadingPlaceholder(); // Loading state
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}'); // Error handling
                  } else if (snapshot.hasData) {
                    Map<String, dynamic> response = snapshot.data as Map<String, dynamic>;
                    List<GraphModel> graphData = (response['data'] as List<dynamic>)
                        .map((item) => GraphModel.fromJson(item))
                        .toList();

                    return buildProgressContainer(
                      context,
                      'Push Up',
                      graphData, // Pass the mapped list of GraphModel
                      PUSH_UP_MIN,
                      PUSH_UP_MIN_UNIT,
                    );
                  }
                  return Text('No data available'); // Fallback if no data
                },
              )
                  : SizedBox();
            }),

            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget buildProgressContainer(
      BuildContext context,
      String title,
      List<GraphModel> data, // Expect a list of GraphModel
      String metric,
      String unit,
      ) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: Get.isDarkMode
          ? boxDecorationWithRoundedCorners(
        borderRadius: radius(16),
        backgroundColor: context.cardColor,
      )
          : boxDecorationRoundedWithShadow(
        16,
        backgroundColor: context.cardColor,
      ),
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          mHeading(title),
          SingleChildScrollView(
            primary: true,
            scrollDirection: Axis.horizontal,
            child: HorizontalBarChart(data).withSize(
              height: 250,
            ),
          ).paddingSymmetric(horizontal: 8),
        ],
      ).onTap(() async {
        bool? res = await ProgressDetailScreen(
          mType: metric,
          mUnit: unit,
          mTitle: title,
        ).launch(context);
        if (res == true) {
          controller.init(); // Re-initiate to refresh the data
        }
      }),
    );
  }

  Widget buildLoadingPlaceholder() {
    return Center(child: CircularProgressIndicator());
  }
}
