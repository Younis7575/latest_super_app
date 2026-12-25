
import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/examTabSelectionCubit.dart';
import 'package:fuodz/E-School/data/models/subject.dart';
import 'package:fuodz/E-School/ui/widgets/customTabBarContainer.dart';
import 'package:fuodz/E-School/ui/widgets/examOfflineListContainer.dart';
import 'package:fuodz/E-School/ui/widgets/examOnlineListContainer.dart';
import 'package:fuodz/E-School/ui/widgets/screenTopBackgroundContainer.dart';
import 'package:fuodz/E-School/ui/widgets/tabBarBackgroundContainer.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/customBackButton.dart';

class ExamContainer extends StatelessWidget {
  final int? childId;
  final List<Subject>? subjects;
  
  const ExamContainer({Key? key, this.childId, this.subjects})
      : super(key: key);

  Widget _buildAppBar(
    BuildContext context,
    String currentTabTitle,
  ) {
    return ScreenTopBackgroundContainer(
      child: LayoutBuilder(
        builder: (context, boxConstraints) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Get.find<AuthController>().isParent()
                  ? const CustomBackButton()
                  : const SizedBox(),
              Align(
                alignment: Alignment.topCenter,
                child: Text(
                  UiUtils.getTranslatedLabel(context, examsKey),
                  style: TextStyle(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    fontSize: UiUtils.screenTitleFontSize,
                  ),
                ),
              ),
              AnimatedAlign(
                curve: UiUtils.tabBackgroundContainerAnimationCurve,
                duration: UiUtils.tabBackgroundContainerAnimationDuration,
                alignment: currentTabTitle == offlineKey
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.centerEnd,
                child: TabBarBackgroundContainer(boxConstraints: boxConstraints),
              ),
              CustomTabBarContainer(
                boxConstraints: boxConstraints,
                alignment: AlignmentDirectional.centerStart,
                isSelected: currentTabTitle == offlineKey,
                onTap: () {
                  Get.find<ExamTabSelectionController>()
                      .changeExamFilterTabTitle(offlineKey);
                },
                titleKey: offlineKey,
              ),
              CustomTabBarContainer(
                boxConstraints: boxConstraints,
                alignment: AlignmentDirectional.centerEnd,
                isSelected: currentTabTitle == onlineKey,
                onTap: () {
                  Get.find<ExamTabSelectionController>()
                      .changeExamFilterTabTitle(onlineKey);
                },
                titleKey: onlineKey,
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final examTabSelectionController = Get.find<ExamTabSelectionController>();

    return Obx(() {
      final currentState = examTabSelectionController.state.value;

      return Stack(
        children: [
          examTabSelectionController.isExamOnline()
              ? ExamOnlineListContainer(childId: childId, subjects: subjects)
              : ExamOfflineListContainer(childId: childId),
          Align(
            alignment: Alignment.topCenter,
            child: _buildAppBar(context, currentState.examFilterTabTitle),
          ),
        ],
      );
    });
  }
}
