import 'package:fuodz/E-School/Controller/assignmentsCubit.dart';
import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/data/models/subject.dart';
import 'package:fuodz/E-School/data/repositories/assignmentRepository.dart';
import 'package:fuodz/E-School/ui/widgets/assignmentFilterBottomsheetContainer.dart';
import 'package:fuodz/E-School/ui/widgets/assignmentsContainer.dart';
import 'package:fuodz/E-School/ui/widgets/assignmentListContainer.dart';
import 'package:fuodz/E-School/ui/widgets/assignmentsSubjectsContainer.dart';
import 'package:fuodz/E-School/ui/widgets/customBackButton.dart';
import 'package:fuodz/E-School/ui/widgets/customRefreshIndicator.dart';
import 'package:fuodz/E-School/ui/widgets/customTabBarContainer.dart';
import 'package:fuodz/E-School/ui/widgets/screenTopBackgroundContainer.dart';
import 'package:fuodz/E-School/ui/widgets/svgButton.dart';
import 'package:fuodz/E-School/ui/widgets/tabBarBackgroundContainer.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChildAssignmentsScreen extends StatelessWidget {
  final int childId;
  final List<Subject> subjects;

  const ChildAssignmentsScreen({
    Key? key,
    required this.childId,
    required this.subjects,
  }) : super(key: key);

  static Route route(RouteSettings routeSettings) {
    final arguments = routeSettings.arguments as Map<String, dynamic>;
    return CupertinoPageRoute(
      builder: (_) {
        Get.put(AssignmentsController(AssignmentRepository()));
        return ChildAssignmentsScreen(
          childId: arguments['childId'],
          subjects: arguments['subjects'],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AssignmentsController controller = Get.find<AssignmentsController>();
    String _assignmentStatusTabTitle = assignedKey;
    int _currentlySelectedSubjectId = 0;
    var selectedAssignmentFilter = AssignmentFilters.assignedDateLatest;

    void fetchAssignments() {
      controller.fetchAssignments(
        childId: childId,
        subjectId: _currentlySelectedSubjectId,
        isSubmitted: _assignmentStatusTabTitle == assignedKey ? 0 : 1,
        useParentApi: true,
      );
    }

    void onTapFilterButton() {
      showModalBottomSheet(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(UiUtils.bottomSheetTopRadius),
            topRight: Radius.circular(UiUtils.bottomSheetTopRadius),
          ),
        ),
        context: context,
        builder: (_) => AssignmentFilterBottomsheetContainer(
          changeAssignmentFilter: (AssignmentFilters assignmentFilter) {
            selectedAssignmentFilter = assignmentFilter;
          },
          initialAssignmentFilterValue: selectedAssignmentFilter,
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          CustomRefreshIndicator(
            displacment: UiUtils.getScrollViewTopPadding(
              context: context,
              appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage,
            ),
            onRefreshCallback: fetchAssignments,
            child: SizedBox(
              height: double.maxFinite,
              child: SingleChildScrollView(
                controller: ScrollController()
                  ..addListener(() {
                    if (controller.hasMore()) {
                      // Fetch more assignmens if scrolled to the bottom
                      controller.fetchMoreAssignments(
                        childId: childId,
                        isSubmitted:
                            _assignmentStatusTabTitle == assignedKey ? 0 : 1,
                        useParentApi: true,
                      );
                    }
                  }),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(
                  top: UiUtils.getScrollViewTopPadding(
                    context: context,
                    appBarHeightPercentage:
                        UiUtils.appBarBiggerHeightPercentage,
                  ),
                ),
                child: Column(
                  children: [
                    AssignmentsSubjectContainer(
                      cubitAndState: "assignment",
                      subjects: subjects,
                      onTapSubject: (int subjectId) {
                        _currentlySelectedSubjectId = subjectId;
                        fetchAssignments();
                      },
                      selectedSubjectId: _currentlySelectedSubjectId,
                    ),
                    SizedBox(
                        height: MediaQuery.of(context).size.height * 0.035),
                    AssignmentListContainer(
                      assignmentTabTitle: _assignmentStatusTabTitle,
                      currentSelectedSubjectId: _currentlySelectedSubjectId,
                      selectedAssignmentFilter: selectedAssignmentFilter,
                      isAssignmentSubmitted:
                          _assignmentStatusTabTitle == assignedKey ? 0 : 1,
                    ),
                  ],
                ),
              ),
            ),
          ),
          ScreenTopBackgroundContainer(
            child: LayoutBuilder(
              builder: (context, boxConstraints) {
                return Stack(
                  children: [
                    const CustomBackButton(),
                    Align(
                      alignment: Alignment.topCenter,
                      child: Text(
                        UiUtils.getTranslatedLabel(context, assignmentsKey),
                        style: TextStyle(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          fontSize: UiUtils.screenTitleFontSize,
                        ),
                      ),
                    ),
                    TabBarBackgroundContainer(boxConstraints: boxConstraints),
                    CustomTabBarContainer(
                      boxConstraints: boxConstraints,
                      alignment: AlignmentDirectional.centerStart,
                      isSelected: _assignmentStatusTabTitle == assignedKey,
                      onTap: () {
                        _assignmentStatusTabTitle = assignedKey;
                        fetchAssignments();
                      },
                      titleKey: assignedKey,
                    ),
                    CustomTabBarContainer(
                      boxConstraints: boxConstraints,
                      alignment: AlignmentDirectional.centerEnd,
                      isSelected: _assignmentStatusTabTitle == submittedKey,
                      onTap: () {
                        _assignmentStatusTabTitle = submittedKey;
                        fetchAssignments();
                      },
                      titleKey: submittedKey,
                    ),
                    Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          end: UiUtils.screenContentHorizontalPadding,
                        ),
                        child: SvgButton(
                          onTap: onTapFilterButton,
                          svgIconUrl: UiUtils.getImagePath("filter_icon.svg"),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
