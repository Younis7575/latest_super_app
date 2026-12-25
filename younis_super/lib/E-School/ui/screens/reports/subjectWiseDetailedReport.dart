import 'package:get/get.dart';
import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/reportTabSelectionCubit.dart';
import 'package:fuodz/E-School/ui/widgets/customCircularProgressIndicator.dart';
import 'package:fuodz/E-School/ui/widgets/noDataContainer.dart';
import 'package:fuodz/E-School/utils/errorMessageKeysAndCodes.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/E-School/data/models/subject.dart';
import 'package:fuodz/E-School/ui/screens/reports/cubits/assignmentReportCubit.dart';
import 'package:fuodz/E-School/ui/screens/reports/cubits/onlineExamReportCubit.dart';
import 'package:fuodz/E-School/ui/widgets/customBackButton.dart';
import 'package:fuodz/E-School/ui/widgets/customTabBarContainer.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/ui/widgets/screenTopBackgroundContainer.dart';
import 'package:fuodz/E-School/ui/widgets/tabBarBackgroundContainer.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';

class SubjectWiseDetailedReport extends StatefulWidget {
  final Subject subject;
  final int? childId;
  const SubjectWiseDetailedReport({
    Key? key,
    required this.subject,
    this.childId,
  }) : super(key: key);

  @override
  SubjectWiseDetailedReportState createState() =>
      SubjectWiseDetailedReportState();

  static Route route(RouteSettings routeSettings) {
    final arguments = routeSettings.arguments as Map<String, dynamic>;
    return CupertinoPageRoute(
      builder: (_) => SubjectWiseDetailedReport(
        subject: arguments['subject'],
        childId: arguments['childId'] ?? 0,
      ),
    );
  }
}

class SubjectWiseDetailedReportState extends State<SubjectWiseDetailedReport> {
  late final ScrollController _reportOnlineExamController = ScrollController()
    ..addListener(_reportOnlineExamScrollListener);
  late final ScrollController _reportAssignmentController = ScrollController()
    ..addListener(_reportAssignmentScrollListener);
  @override
  void initState() {
    super.initState();
    final reportTabSelectionController =
        Get.find<ReportTabSelectionController>();

    Future.delayed(Duration.zero, () {
      if (reportTabSelectionController.isReportAssignment()) {
        getAssignmentReport();
      } else {
        getExamOnlineReport();
      }
    });
  }

  @override
  void dispose() {
    _reportOnlineExamController.removeListener(_reportOnlineExamScrollListener);
    _reportAssignmentController.removeListener(_reportAssignmentScrollListener);
    _reportOnlineExamController.dispose();
    _reportAssignmentController.dispose();
    super.dispose();
  }

  void getAssignmentReport() {
    final assignmentReportController = Get.find<AssignmentReportController>();
    final authController = Get.find<AuthController>();

    assignmentReportController.getAssignmentReport(
      subjectId: widget.subject.id,
      childId: widget.childId ?? 0,
      useParentApi: authController.isParent(),
    );
  }

  void getExamOnlineReport() {
    final onlineExamReportController = Get.find<OnlineExamReportController>();
    final authController = Get.find<AuthController>();

    onlineExamReportController.getExamOnlineReport(
      subjectId: widget.subject.id,
      childId: widget.childId ?? 0,
      useParentApi: authController.isParent(),
    );
  }

  void _reportAssignmentScrollListener() {
    if (_reportAssignmentController.offset ==
        _reportAssignmentController.position.maxScrollExtent) {
      final assignmentReportController = Get.find<AssignmentReportController>();

      if (assignmentReportController.hasMore()) {
        assignmentReportController.getMoreAssignmentReport(
          childId: widget.childId ?? 0,
          useParentApi: Get.find<AuthController>().isParent(),
        );
      }
    }
  }

  void _reportOnlineExamScrollListener() {
    if (_reportOnlineExamController.offset ==
        _reportOnlineExamController.position.maxScrollExtent) {
      final onlineExamReportController = Get.find<OnlineExamReportController>();

      if (onlineExamReportController.hasMore()) {
        onlineExamReportController.getMoreExamOnlineReport(
          childId: widget.childId ?? 0,
          useParentApi: Get.find<AuthController>().isParent(),
        );
      }
    }
  }

  Widget buildReportAppBar(ReportTabSelectionController currentState) {
    return ScreenTopBackgroundContainer(
      child: LayoutBuilder(
        builder: (context, boxConstraints) {
          return Stack(
            children: [
              const CustomBackButton(),
              Align(
                alignment: Alignment.topCenter,
                child: Text(
                  widget.subject.showType
                      ? widget.subject.subjectNameWithType
                      : widget.subject.name,
                  style: TextStyle(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    fontSize: UiUtils.screenTitleFontSize,
                  ),
                ),
              ),
              AnimatedAlign(
                curve: UiUtils.tabBackgroundContainerAnimationCurve,
                duration: UiUtils.tabBackgroundContainerAnimationDuration,
                alignment:
                    currentState.reportFilterTabTitle.value == assignmentKey
                        ? AlignmentDirectional.centerStart
                        : AlignmentDirectional.centerEnd,
                child:
                    TabBarBackgroundContainer(boxConstraints: boxConstraints),
              ),
              CustomTabBarContainer(
                boxConstraints: boxConstraints,
                alignment: AlignmentDirectional.centerStart,
                isSelected:
                    currentState.reportFilterTabTitle.value == assignmentKey,
                onTap: () {
                  Get.find<ReportTabSelectionController>()
                      .changeReportFilterTabTitle(assignmentKey);
                  getAssignmentReport();
                },
                titleKey: assignmentKey,
              ),
              CustomTabBarContainer(
                boxConstraints: boxConstraints,
                alignment: AlignmentDirectional.centerEnd,
                isSelected:
                    currentState.reportFilterTabTitle.value == onlineExamKey,
                onTap: () {
                  Get.find<ReportTabSelectionController>()
                      .changeReportFilterTabTitle(onlineExamKey);
                  getExamOnlineReport();
                },
                titleKey: onlineExamKey,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget setSectionTitle({required String titleTxt, required int totalVal}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        (totalVal != 0) ? "$titleTxt -> $totalVal" : titleTxt,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: UiUtils.getColorScheme(context).secondary,
        ),
      ),
    );
  }

  Widget setProgressbar({
    required double val,
    required Color bgColor,
    required Color valueColor,
  }) {
    return SizedBox(
      height: MediaQuery.of(context).size.width * (0.25),
      width: MediaQuery.of(context).size.width * (0.25),
      child: CircularProgressIndicator(
        strokeWidth: 8,
        value: val.isNaN ? 0 : val,
        backgroundColor: bgColor,
        valueColor: AlwaysStoppedAnimation<Color>(valueColor),
      ),
    );
  }

  Widget setStatsChart({
    required Color baseColor,
    required Color progressColor,
    required double progressValue,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      child: setProgressbar(
        val: progressValue,
        bgColor: baseColor,
        valueColor: progressColor,
      ),
    );
  }

  Widget setStatsText({
    Color? indicatorColor,
    required String titleTxt,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      child: Row(
        children: [
          if (indicatorColor != null)
            Container(
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                color: indicatorColor,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          10.sizedBoxWidth,
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  style: TextStyle(
                    fontSize: 16.0,
                    color: UiUtils.getColorScheme(context)
                        .secondary
                        .withOpacity(0.75),
                  ),
                  text: "$titleTxt : ",
                ),
                TextSpan(
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16.0,
                    color: UiUtils.getColorScheme(context).secondary,
                  ),
                  text: value,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget totalAssignmentAndPointsSection({
    required String titleTxt,
    required int titleValue,
    required String statsTitle1,
    required String statsTitle2,
    required String statsValue1,
    required String statsValue2,
    Color? baseColor,
    required Color progressColor,
    required double progressValue,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 5.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          setSectionTitle(titleTxt: titleTxt, totalVal: titleValue),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                width: 2,
                color: UiUtils.getColorScheme(context).background,
              ),
            ),
            child: Row(
              children: [
                if (baseColor != null)
                  setStatsChart(
                    progressValue: progressValue,
                    progressColor: progressColor,
                    baseColor: baseColor,
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    (baseColor != null)
                        ? setStatsText(
                            indicatorColor: progressColor,
                            titleTxt: statsTitle1,
                            value: statsValue1,
                          )
                        : setStatsText(
                            titleTxt: statsTitle1,
                            value: statsValue1,
                          ),
                    setStatsText(
                      indicatorColor: baseColor,
                      titleTxt: statsTitle2,
                      value: statsValue2,
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget assignmentPointsDetails(AssignmentReportController state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        setSectionTitle(
          titleTxt:
              "${UiUtils.getTranslatedLabel(context, assignmentKey)} ${UiUtils.getTranslatedLabel(context, pointsKey)}",
          totalVal: 0,
        ),
        distinctPointValue(state),
      ],
    );
  }

  Widget pointsBackgroundContainer(Widget child) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.background,
        borderRadius: BorderRadius.circular(10.0),
      ),
      width: MediaQuery.of(context).size.width * (0.90),
      margin: const EdgeInsets.only(bottom: 25),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
      child: child,
    );
  }

  Widget distinctPointValue(AssignmentReportController state) {
    return Column(
      children: List.generate(
        state.submittedAssignmentWithPointsData.value.data!.length,
        (index) => pointsBackgroundContainer(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${UiUtils.getTranslatedLabel(context, pointsKey)} : ${state.submittedAssignmentWithPointsData.value.data![index].obtainedPoints ?? 0} / ${state.submittedAssignmentWithPointsData.value.data![index].totalPoints ?? 0}",
                style: TextStyle(
                  color: UiUtils.getColorScheme(context).onBackground,
                  fontWeight: FontWeight.w600,
                  fontSize: UiUtils.screenTitleFontSize,
                ),
              ),
              Text(
                state.submittedAssignmentWithPointsData.value.data![index]
                    .assignmentName!,
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget onlineExamPointsDetails(OnlineExamReportController state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        setSectionTitle(
          titleTxt:
              "${UiUtils.getTranslatedLabel(context, onlineExamKey)} ${UiUtils.getTranslatedLabel(context, pointsKey)}",
          totalVal: 0,
        ),
        distinctOnlineExamPointValue(state),
      ],
    );
  }

  Widget distinctOnlineExamPointValue(OnlineExamReportController state) {
    return Column(
      children: List.generate(
        state.examList.value!.data!.length,
        (index) => pointsBackgroundContainer(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${UiUtils.getTranslatedLabel(context, pointsKey)} : ${state.examList.value!.data![index].obtainedMarks} / ${state.examList.value!.data![index].totalMarks}",
                style: TextStyle(
                  color: UiUtils.getColorScheme(context).onBackground,
                  fontWeight: FontWeight.w600,
                  fontSize: UiUtils.screenTitleFontSize,
                ),
              ),
              Text(state.examList.value!.data![index].title!)
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportError(String error, VoidCallback onTapRetry) {
    return Padding(
      padding: EdgeInsets.only(
        top: UiUtils.getScrollViewTopPadding(
          context: context,
          appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage,
        ),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: error == ErrorMessageKeysAndCode.noOnlineExamReportFoundCode
            ? NoDataContainer(
                titleKey:
                    ErrorMessageKeysAndCode.getErrorMessageKeyFromCode(error),
              )
            : ErrorContainer(
                errorMessageCode: error,
                errorMessage: error,
                onTapRetry: onTapRetry,
              ),
      ),
    );
  }

  Widget buildStudentReport() {
    final reportTabSelectionController =
        Get.find<ReportTabSelectionController>();
    final assignmentReportController = Get.find<AssignmentReportController>();
    final onlineExamReportController = Get.find<OnlineExamReportController>();

    return Obx(() {
      if (reportTabSelectionController.reportFilterTabTitle.value ==
          assignmentKey) {
        // Assignment
        return Obx(() {
          final state = assignmentReportController;
          if (!state.isLoading.value && state.errorMessage.isEmpty) {
            return SingleChildScrollView(
              controller: _reportAssignmentController,
              padding: EdgeInsets.only(
                top: UiUtils.getScrollViewTopPadding(
                  context: context,
                  appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage,
                ),
              ),
              child: Column(
                children: [
                  totalAssignmentAndPointsSection(
                    progressValue: state.submittedAssignments.value /
                        state.assignments.value,
                    progressColor: UiUtils.getColorScheme(context).error,
                    baseColor: UiUtils.getColorScheme(context).onPrimary,
                    statsTitle1:
                        UiUtils.getTranslatedLabel(context, submittedKey),
                    statsValue1: state.submittedAssignments.value.toString(),
                    statsTitle2:
                        UiUtils.getTranslatedLabel(context, pendingKey),
                    statsValue2: state.unsubmittedAssignments.value.toString(),
                    titleTxt:
                        "${UiUtils.getTranslatedLabel(context, totalKey)} ${UiUtils.getTranslatedLabel(context, assignmentsKey)}",
                    titleValue: state.assignments.value,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      "* ${UiUtils.getTranslatedLabel(context, reportNoteKey)}",
                    ),
                  ),
                  totalAssignmentAndPointsSection(
                    statsTitle1:
                        UiUtils.getTranslatedLabel(context, obtainedKey),
                    statsValue1: state.totalObtainedPoints.value,
                    statsTitle2:
                        UiUtils.getTranslatedLabel(context, percentageKey),
                    statsValue2: '${state.percentage.value} %',
                    titleTxt:
                        "${UiUtils.getTranslatedLabel(context, totalKey)} ${UiUtils.getTranslatedLabel(context, pointsKey)}",
                    titleValue: int.parse(state.totalPoints.value),
                    progressValue: int.parse(state.totalObtainedPoints.value) /
                        int.parse(state.totalPoints.value),
                    progressColor: UiUtils.getColorScheme(context).primary,
                  ),
                  assignmentPointsDetails(state)
                ],
              ),
            );
          }
          if (!state.isLoading.value) {
            return _buildReportError(
              state.errorMessage.value,
              getAssignmentReport,
            );
          }
          return Center(
            child: CustomCircularProgressIndicator(
              indicatorColor: UiUtils.getColorScheme(context).primary,
            ),
          );
        });
      } else {
        // Online exam
        return Obx(() {
          final state = onlineExamReportController;
          if (!state.isLoading.value &&
              state.errorMessage.isEmpty &&
              state.examList.value != null) {
            return SingleChildScrollView(
              controller: _reportOnlineExamController,
              padding: EdgeInsets.only(
                top: UiUtils.getScrollViewTopPadding(
                  context: context,
                  appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage,
                ),
              ),
              child: Column(
                children: [
                  totalAssignmentAndPointsSection(
                    progressValue:
                        state.attempted.value / state.totalExams.value,
                    progressColor: UiUtils.getColorScheme(context).error,
                    baseColor: UiUtils.getColorScheme(context).onPrimary,
                    statsTitle1:
                        UiUtils.getTranslatedLabel(context, attemptedKey),
                    statsValue1: state.attempted.value.toString(),
                    statsTitle2: UiUtils.getTranslatedLabel(context, missedKey),
                    statsValue2: state.missedExams.value.toString(),
                    titleTxt:
                        "${UiUtils.getTranslatedLabel(context, totalKey)} ${UiUtils.getTranslatedLabel(context, onlineExamKey)}",
                    titleValue: state.totalExams.value,
                  ),
                  totalAssignmentAndPointsSection(
                    progressValue: int.parse(state.totalObtainedMarks.value) /
                        int.parse(state.totalMarks.value),
                    progressColor: UiUtils.getColorScheme(context).primary,
                    statsTitle1:
                        UiUtils.getTranslatedLabel(context, obtainedKey),
                    statsValue1: state.totalObtainedMarks.value,
                    statsTitle2:
                        UiUtils.getTranslatedLabel(context, percentageKey),
                    statsValue2: "${state.percentage.value} %",
                    titleTxt:
                        "${UiUtils.getTranslatedLabel(context, totalKey)} ${UiUtils.getTranslatedLabel(context, pointsKey)}",
                    titleValue: int.parse(state.totalMarks.value),
                  ),
                  onlineExamPointsDetails(state)
                ],
              ),
            );
          }
          if (state.errorMessage.isNotEmpty) {
            return _buildReportError(
              state.errorMessage.value,
              getExamOnlineReport,
            );
          }
          return Center(
            child: CustomCircularProgressIndicator(
              indicatorColor: UiUtils.getColorScheme(context).primary,
            ),
          );
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final reportTabSelectionController =
        Get.find<ReportTabSelectionController>();

    return Scaffold(
      body: Stack(
        children: [
          buildStudentReport(),
          Obx(() {
            // Read here: the app bar only reads it later, in its LayoutBuilder.
            reportTabSelectionController.reportFilterTabTitle.value;
            return buildReportAppBar(reportTabSelectionController);
          }),
        ],
      ),
    );
  }
}
