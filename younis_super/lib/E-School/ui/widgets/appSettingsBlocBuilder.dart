import 'package:fuodz/E-School/Controller/appSettingsCubit.dart';
import 'package:fuodz/E-School/ui/widgets/customCircularProgressIndicator.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_html/flutter_html.dart';

class AppSettingsBlocBuilder extends StatelessWidget {
  final String appSettingsType;

  const AppSettingsBlocBuilder({Key? key, required this.appSettingsType})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AppSettingsController>();
    return Obx(
      () {
        if (!controller.isLoading.value && controller.errorMessage.isEmpty) {
          return SingleChildScrollView(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).size.height *
                  (UiUtils.appBarSmallerHeightPercentage + 0.025),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Html(data: controller.appSettings),
                )
              ],
            ),
          );
        }
        if (!controller.isLoading.value) {
          return Center(
            child: ErrorContainer(
              errorMessageCode: controller.errorMessage.value,
              errorMessage: controller.errorMessage.value,
              onTapRetry: () {
                controller.fetchAppSettings(type: appSettingsType);
              },
            ),
          );
        }
        return Center(
          child: CustomCircularProgressIndicator(
            indicatorColor: Theme.of(context).colorScheme.primary,
          ),
        );
      },
    );
  }
}
