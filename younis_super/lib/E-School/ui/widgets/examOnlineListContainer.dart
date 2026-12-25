import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/examTabSelectionCubit.dart';
import 'package:fuodz/E-School/Controller/examsOnlineCubit.dart';
import 'package:fuodz/E-School/Controller/studentSubjectAndSlidersCubit.dart';
import 'package:fuodz/E-School/app/routes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart'; // Change from flutter_bloc to get

import 'package:fuodz/E-School/data/models/examsOnline.dart';
import 'package:fuodz/E-School/data/models/subject.dart';

import 'package:fuodz/E-School/ui/widgets/assignmentsSubjectsContainer.dart';
import 'package:fuodz/E-School/ui/widgets/customRefreshIndicator.dart';
import 'package:fuodz/E-School/ui/widgets/customShimmerContainer.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/ui/widgets/examOnlineKeyBottomsheetContainer.dart';
import 'package:fuodz/E-School/ui/widgets/listItemForOnlineExamAndOnlineResult.dart';
import 'package:fuodz/E-School/ui/widgets/noDataContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoadingContainer.dart';

import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';

class ExamOnlineListContainer extends StatefulWidget {
  final int? childId;
  final List<Subject>? subjects;

  const ExamOnlineListContainer({Key? key, this.childId, this.subjects})
      : super(key: key);

  @override
  State<ExamOnlineListContainer> createState() =>
      _ExamOnlineListContainerState();
}

class _ExamOnlineListContainerState extends State<ExamOnlineListContainer> {
  final ExamsOnlineController examsOnlineController = Get.find();

  late final ScrollController _scrollController = ScrollController()
    ..addListener(_onScroll);

  @override
  void initState() {
    super.initState();
    fetchExamsList();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.offset ==
            _scrollController.position.maxScrollExtent &&
        examsOnlineController.hasMore()) {
      examsOnlineController.getMoreExamsOnline(
        childId: widget.childId ?? 0,
        useParentApi: Get.find<AuthController>().isParent(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomRefreshIndicator(
      displacment: UiUtils.getScrollViewTopPadding(
        context: context,
        appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage,
      ),
      onRefreshCallback: () {
        if (kDebugMode) {
          print("refresh - fetch exams list");
        }
        fetchExamsList();
      },
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: UiUtils.getScrollViewBottomPadding(context),
          top: UiUtils.getScrollViewTopPadding(
            context: context,
            appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage,
          ),
        ),
        child: Column(
          children: [
            buildMySubjectsListContainer(),
            Obx(() {
              final state = examsOnlineController.state.value;
              if (state is ExamsOnlineFetchSuccess) {
                return state.examList.isEmpty
                    ? const NoDataContainer(titleKey: noExamsFoundKey)
                    : Column(
                        children: [
                          SizedBox(
                            height:
                                MediaQuery.of(context).size.height * (0.035),
                          ),
                          _buildExamOnlineList(state.examList),
                          if (state.fetchMoreExamsInProgress)
                            _buildExamShimmerLoadingContainer(),
                        ],
                      );
              }
              if (state is ExamsOnlineFetchFailure) {
                return ErrorContainer(
                  errorMessageCode: state.errorMessage,
                  onTapRetry: () {
                    if (kDebugMode) {
                      print("Retry - fetch exams list");
                    }
                    fetchExamsList();
                  }, errorMessage: "Error",
                );
              }
              return _buildExamLoading();
            }),
          ],
        ),
      ),
    );
  }

  void fetchExamsList() {
    Future.delayed(Duration.zero, () {
      examsOnlineController.getExamsOnline(
        subjectId: Get.find<ExamTabSelectionController>().examFilterBySubjectId,
        childId: widget.childId ?? 0,
        useParentApi: Get.find<AuthController>().isParent(),
      );
    });
  }

  Widget _buildExamOnlineList(List<ExamsOnline> examList) {
    return SingleChildScrollView(
      child: Align(
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(
            examList.length,
            (index) => ListItemForOnlineExamAndOnlineResult(
              examStartingDate: examList[index].startDate,
              examEndingDate: examList[index].endDate,
              examName: examList[index].title,
              subjectName: examList[index].subject.showType
                  ? examList[index].subject.subjectNameWithType
                  : examList[index].subject.name,
              totalMarks: examList[index].totalMarks,
              isSubjectSelected: Get.find<ExamTabSelectionController>().examFilterBySubjectId != 0,
              marks: '',
              onItemTap: () {
                // The server knows whether the exam has started or is over.
                if (!Get.find<AuthController>().isParent()) {
                  onTapOnlineExam(examList[index]);
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExamShimmerLoadingContainer() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(
        horizontal: UiUtils.screenContentHorizontalPaddingInPercentage *
            MediaQuery.of(context).size.width,
      ),
      child: ShimmerLoadingContainer(
        child: LayoutBuilder(
          builder: (context, boxConstraints) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * (0.035),
                ),
                ShimmerLoadingContainer(
                  child: CustomShimmerContainer(
                    height: 9,
                    width: boxConstraints.maxWidth * (0.3),
                  ),
                ),
                SizedBox(
                  height: boxConstraints.maxWidth * (0.02),
                ),
                ShimmerLoadingContainer(
                  child: CustomShimmerContainer(
                    height: 10,
                    width: boxConstraints.maxWidth * (0.8),
                  ),
                ),
                SizedBox(
                  height: boxConstraints.maxWidth * (0.1),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildExamLoading() {
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(
              UiUtils.defaultShimmerLoadingContentCount,
              (index) => _buildExamShimmerLoadingContainer(),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildMySubjectsListContainer() {
    return Obx(() {
      final subjects = Get.find<StudentSubjectsAndSlidersController>().getSubjectsForAssignmentContainer();
      final selectedSubjectId = Get.find<ExamTabSelectionController>().examFilterBySubjectId;

      return AssignmentsSubjectContainer(
        cubitAndState: "onlineExam",
        subjects: subjects,
        onTapSubject: (subjectId) {
          Get.find<ExamTabSelectionController>().changeExamFilterBySubjectId(subjectId);
          fetchExamsList();
        },
        selectedSubjectId: selectedSubjectId,
      );
    });
  }

  void onTapOnlineExam(ExamsOnline exam) {
    showModalBottomSheet(
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      elevation: 5.0,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      builder: (context) {
        return ExamOnlineKeyBottomsheetContainer(
          navigateToExamScreen: () => navigateToExamScreen(exam),
          exam: exam,
        );
      },
    );
  }

  void navigateToExamScreen(ExamsOnline exam) {
    final navigator = Navigator.of(context);
    navigator.pop(); // Close bottom sheet
    navigator.pushNamed(Routes.examOnline, arguments: {"exam": exam}).then((_) {
      if (mounted) fetchExamsList();
    });
  }
}
