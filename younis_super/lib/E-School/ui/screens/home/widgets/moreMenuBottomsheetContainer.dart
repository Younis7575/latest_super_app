import 'package:fuodz/E-School/ui/widgets/customUserProfileImageWidget.dart';
import 'dart:math';
import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/app/routes.dart';
import 'package:fuodz/E-School/utils/homeBottomsheetMenu.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

// Shown when the svg icon is not bundled with the app.
const Map<String, IconData> _fallbackIcons = {
  attendanceKey: Icons.event_available,
  timeTableKey: Icons.schedule,
  noticeBoardKey: Icons.campaign,
  examsKey: Icons.quiz,
  resultKey: Icons.grading,
  reportsKey: Icons.bar_chart,
  parentProfileKey: Icons.family_restroom,
  holidaysKey: Icons.beach_access,
  settingsKey: Icons.settings,
};

class MoreMenuBottomsheetContainer extends StatelessWidget {
  final Function onTapMoreMenuItemContainer;
  final Function closeBottomMenu;
  const MoreMenuBottomsheetContainer({
    Key? key,
    required this.onTapMoreMenuItemContainer,
    required this.closeBottomMenu,
  }) : super(key: key);

  Widget _buildMoreMenuContainer({
    required BuildContext context,
    required BoxConstraints boxConstraints,
    required String iconUrl,
    required String title,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: GestureDetector(
        onTap: () {
          onTapMoreMenuItemContainer(
            homeBottomSheetMenu.indexWhere((element) => element.title == title),
          );
        },
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context)
                      .colorScheme
                      .onBackground
                      .withOpacity(0.5),
                ),
                color:
                    Theme.of(context).colorScheme.onSecondary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15.0),
              ),
              margin: EdgeInsets.symmetric(
                horizontal: boxConstraints.maxWidth * (0.065),
              ),
              width: boxConstraints.maxWidth * (0.2),
              height: boxConstraints.maxWidth * (0.2),
              padding: const EdgeInsets.all(12.5),
              child: SvgPicture.asset(
                iconUrl,
                errorBuilder: (_, __, ___) =>
                    Icon(_fallbackIcons[title] ?? Icons.apps),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: boxConstraints.maxWidth * (0.3),
              child: Text(
                UiUtils.getTranslatedLabel(context, title),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                  fontSize: 14.0,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 25.0, right: 25.0, left: 25.0),
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, boxConstraints) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    height: boxConstraints.maxWidth * (0.22),
                    width: boxConstraints.maxWidth * (0.22),
                    decoration: BoxDecoration(
                      border: Border.all(
                        width: 2.0,
                        color: Theme.of(context).colorScheme.onBackground,
                      ),
                      borderRadius: BorderRadius.circular(
                        boxConstraints.maxWidth * (0.11),
                      ),
                    ),
                    child: CustomUserProfileImageWidget(
                      profileUrl:
                          Get.find<AuthController>().getStudentDetails().image,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(
                    width: boxConstraints.maxWidth * (0.075),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Get.find<AuthController>()
                              .getStudentDetails()
                              .getFullName(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.secondary,
                            fontWeight: FontWeight.w500,
                            fontSize: 18.0,
                          ),
                        ),
                        Row(
                          children: [
                            Flexible(
                              child: GetBuilder<AuthController>(
                                init: Get.find<AuthController>(),
                                builder: (controller) {
                                  final studentDetails =
                                      controller.getStudentDetails();
                                  return Text(
                                    "${UiUtils.getTranslatedLabel(context, classKey)} : ${studentDetails.classSectionName}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w400,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onBackground,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(
                              width: 10.0,
                            ),
                            Container(
                              width: 1.5,
                              height: 12.0,
                              color: Theme.of(context).colorScheme.onBackground,
                            ),
                            const SizedBox(
                              width: 10.0,
                            ),
                            Flexible(
                              child: Text(
                                "${UiUtils.getTranslatedLabel(context, rollNoKey)} : ${Get.find<AuthController>().getStudentDetails().rollNumber}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w400,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onBackground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      closeBottomMenu();

                      // Use Get.find<AuthController>() to access the AuthController
                      final studentDetails =
                          Get.find<AuthController>().getStudentDetails();

                      Navigator.of(context).pushNamed(
                        Routes.studentProfile,
                        arguments: studentDetails,
                      );
                    },
                    icon: Transform.rotate(
                      angle: pi,
                      child: Icon(
                        Icons.arrow_back_ios,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                  )
                ],
              ),
              Divider(
                color: Theme.of(context).colorScheme.onBackground,
                height: 50,
              ),
              Wrap(
                children: homeBottomSheetMenu
                    .map(
                      (e) => _buildMoreMenuContainer(
                        context: context,
                        boxConstraints: boxConstraints,
                        iconUrl: e.iconUrl,
                        title: e.title,
                      ),
                    )
                    .toList(),
              ),
              SizedBox(
                height: UiUtils.getScrollViewBottomPadding(context),
              ),
            ],
          );
        },
      ),
    );
  }
}
