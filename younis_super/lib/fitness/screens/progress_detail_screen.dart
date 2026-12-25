import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/screens/no_data_screen.dart';
import 'package:fuodz/fitness/components/progress_component.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/components/horizontal_bar_chart.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/setting_item_widget.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/models/graph_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/fitness_controller/ProgressDetailController.dart';

import 'package:get/get.dart';

class ProgressDetailScreen extends StatelessWidget {
  final String? mType;
  final String? mUnit;
  final String? mTitle;

  ProgressDetailScreen({this.mType, this.mUnit, this.mTitle});

  @override
  Widget build(BuildContext context) {
    final ProgressDetailController controller = Get.put(ProgressDetailController(mType));

    return Scaffold(
      appBar: AppBar(
        title: Text(mTitle ?? ''),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'month') {
                controller.init(isFilter: true, isFilterType: 'month');
              } else if (value == 'year') {
                controller.init(isFilter: true, isFilterType: 'year');
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'month', child: Text('Month')),
              PopupMenuItem(value: 'year', child: Text('Year')),
            ],
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await showModalBottomSheet(
            isScrollControlled: true,
            context: context,
            builder: (context) {
              return ProgressComponent(
                mType: mType,
                mUnit: mUnit,
                onCall: () => controller.init(),
              );
            },
          );
        },
        child: Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (controller.mGraphModel.value == null || controller.mGraphModel.value!.data!.isEmpty) {
          return NoDataScreen(mTitle: 'No Data Found').center();
        }

        return SingleChildScrollView(
          // controller: controller.scrollController,
          child: Column(
            children: [
              HorizontalBarChart(controller.mGraphModel.value!.data!).withSize(  height: 280),
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(vertical: 16),
                itemCount: controller.mGraphModel.value!.data!.length,
                itemBuilder: (context, index) {
                  var data = controller.mGraphModel.value!.data![index];
                  return ListTile(
                    title: Text('${data.value} ${data.unit}'),
                    trailing: Text(progressDateStringWidget(data.date.toString())),
                    onTap: () async {
                      await showModalBottomSheet(
                        isScrollControlled: true,
                        context: context,
                        builder: (context) {
                          return ProgressComponent(
                            mGraphModel: data,
                            mType: mType,
                            mUnit: mUnit,
                            onCall: () => controller.init(),
                          );
                        },
                      );
                    },
                  );
                },
                separatorBuilder: (context, index) => Divider(thickness: 0.3),
              ),
            ],
          ),
        );
      }),
    );
  }
}
