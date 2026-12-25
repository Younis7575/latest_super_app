import 'package:fuodz/E-School/Controller/resultTabSelectionCubit.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:fuodz/E-School/app/routes.dart';
import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/resultsCubit.dart';
import 'package:fuodz/E-School/Controller/resultsOnlineCubit.dart';
import 'package:fuodz/E-School/Controller/studentSubjectAndSlidersCubit.dart';

import 'package:fuodz/E-School/data/models/result.dart';
import 'package:fuodz/E-School/data/models/resultOnline.dart';
import 'package:fuodz/E-School/data/models/subject.dart';

import 'package:fuodz/E-School/ui/widgets/assignmentsSubjectsContainer.dart';
import 'package:fuodz/E-School/ui/widgets/customBackButton.dart';
import 'package:fuodz/E-School/ui/widgets/customRefreshIndicator.dart';
import 'package:fuodz/E-School/ui/widgets/customShimmerContainer.dart';
import 'package:fuodz/E-School/ui/widgets/customTabBarContainer.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/ui/widgets/listItemForExamAndResult.dart';
import 'package:fuodz/E-School/ui/widgets/listItemForOnlineExamAndOnlineResult.dart';
import 'package:fuodz/E-School/ui/widgets/noDataContainer.dart';
import 'package:fuodz/E-School/ui/widgets/screenTopBackgroundContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoadingContainer.dart';
import 'package:fuodz/E-School/ui/widgets/tabBarBackgroundContainer.dart';

import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:get/get.dart';

class ResultsContainer extends StatefulWidget {
  final int? childId;
  final List<Subject>? subjects;

  const ResultsContainer({Key? key, this.childId, this.subjects})
      : super(key: key);

  @override
  State<ResultsContainer> createState() => _ResultsContainerState();
}

class _ResultsContainerState extends State<ResultsContainer> {
  late final ScrollController _scrollController = ScrollController()
    ..addListener(_resultsScrollListener);
  //same for both Online and Offline Result

  @override
  void initState() {
    Future.delayed(Duration.zero, () {
      fetchResults();
      fetchOnlineResults();
    });
    super.initState();
  }

  void fetchResults() {
  final resultsController = Get.find<ResultsController>();
  final authController = Get.find<AuthController>();

  resultsController.fetchResults(
    useParentApi: authController.isParent(),
    childId: widget.childId,
  );
}


void _resultsScrollListener() {
  if (_scrollController.offset == _scrollController.position.maxScrollExtent) {
    final resultTabSelectionController = Get.find<ResultTabSelectionController>();
    final authController = Get.find<AuthController>();

    if (resultTabSelectionController.isResultOnline()) {
      final resultOnlineController = Get.find<ResultsOnlineController>();
      if (resultOnlineController.hasMore()) {
        resultOnlineController.fetchMoreResultsOnline(
          useParentApi: authController.isParent(),
          childId: widget.childId ?? 0,
          subjectId:
              resultTabSelectionController.state.value.resultFilterBySubjectId,
        );
        // Scroll to last in order for users to see the progress
        Future.delayed(const Duration(milliseconds: 10), () {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeIn,
          );
        });
      }
    } else {
      final resultsController = Get.find<ResultsController>();
      if (resultsController.hasMore()) {
        resultsController.fetchMoreResults(
          useParentApi: authController.isParent(),
          childId: widget.childId,
        );
        // Scroll to last in order for users to see the progress
        Future.delayed(const Duration(milliseconds: 10), () {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeIn,
          );
        });
      }
    }
  }
}


  @override
  void dispose() {
    _scrollController.removeListener(_resultsScrollListener);
    _scrollController.dispose();
    super.dispose();
  }

 Widget _buildAppBar(ResultTabSelectionState currentState) {
  final resultTabSelectionController = Get.find<ResultTabSelectionController>();
  final authController = Get.find<AuthController>();

  return ScreenTopBackgroundContainer(
    child: LayoutBuilder(
      builder: (context, boxConstraints) {
        return Stack(
          children: [
            authController.isParent() 
                ? const CustomBackButton() 
                : const SizedBox.shrink(),
            Align(
              alignment: Alignment.topCenter,
              child: Text(
                UiUtils.getTranslatedLabel(context, resultsKey),
                style: TextStyle(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  fontSize: UiUtils.screenTitleFontSize,
                ),
              ),
            ),
            Obx(() {
              return AnimatedAlign(
                curve: UiUtils.tabBackgroundContainerAnimationCurve,
                duration: UiUtils.tabBackgroundContainerAnimationDuration,
                alignment: resultTabSelectionController.currentState.resultFilterTabTitle == offlineKey
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.centerEnd,
                child: TabBarBackgroundContainer(boxConstraints: boxConstraints),
              );
            }),
            CustomTabBarContainer(
              boxConstraints: boxConstraints,
              alignment: AlignmentDirectional.centerStart,
              isSelected: resultTabSelectionController.currentState.resultFilterTabTitle == offlineKey,
              onTap: () {
                resultTabSelectionController.changeResultFilterTabTitle(offlineKey);
              },
              titleKey: offlineKey,
            ),
            CustomTabBarContainer(
              boxConstraints: boxConstraints,
              alignment: AlignmentDirectional.centerEnd,
              isSelected: resultTabSelectionController.currentState.resultFilterTabTitle == onlineKey,
              onTap: () {
                resultTabSelectionController.changeResultFilterTabTitle(onlineKey);
              },
              titleKey: onlineKey,
            ),
          ],
        );
      },
    ),
  );
}

  Widget _buildResultDetailsShimmerLoadingContainer() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 12.5),
      width: MediaQuery.of(context).size.width * (0.85),
      height: 80.0,
      child: LayoutBuilder(
        builder: (context, boxConstraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerLoadingContainer(
                child: CustomShimmerContainer(
                  width: boxConstraints.maxWidth * (0.7),
                ),
              ),
              SizedBox(
                height: boxConstraints.maxHeight * (0.25),
              ),
              ShimmerLoadingContainer(
                child: CustomShimmerContainer(
                  width: boxConstraints.maxWidth * (0.5),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
Widget _buildResultDetailsContainer({
  required Result result,
  required int index,
  required int totalResults,
}) {
  final resultsController = Get.find<ResultsController>();
  final authController = Get.find<AuthController>();

  return Column(
    children: [
      ListItemForExamAndResult(
        index: index,
        examStartingDate: result.examDate,
        examName: result.examName,
        resultGrade: result.grade,
        resultPercentage: result.percentage,
        onItemTap: () {
          Navigator.of(context).pushNamed(
            Routes.result,
            arguments: {"childId": widget.childId, "result": result},
          );
        },
      ),
      Obx(() {
        final loadingMore = resultsController.fetchMoreResultsInProgress.value;
        if (index == (totalResults - 1)) {
          if (resultsController.hasMore() && loadingMore) {
            return _buildResultDetailsShimmerLoadingContainer();
          }
          if (resultsController.hasMore() && resultsController.moreResultsFetchError.value) {
            return Center(
              child: CupertinoButton(
                child: Text(UiUtils.getTranslatedLabel(context, retryKey)),
                onPressed: () {
                  resultsController.fetchMoreResults(
                    useParentApi: authController.isParent(),
                    childId: widget.childId,
                  );
                },
              ),
            );
          }
        }
        return SizedBox.shrink(); // Return an empty widget if conditions are not met
      }),
    ],
  );
}


 Widget buildOfflineResults() {
  final resultsController = Get.find<ResultsController>();

  return Align(
    alignment: Alignment.topCenter,
    child: CustomRefreshIndicator(
      onRefreshCallback: fetchResults,
      displacment: UiUtils.getScrollViewTopPadding(
        context: context,
        appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage,
      ),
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
        child: Obx(() {
          if (resultsController.isLoading.value) {
            return Column(
              children: List.generate(
                UiUtils.defaultShimmerLoadingContentCount,
                (index) => _buildResultDetailsShimmerLoadingContainer(),
              ),
            );
          }
          if (resultsController.errorMessage.isNotEmpty) {
            return ErrorContainer(
              errorMessageCode: resultsController.errorMessage.value,
              errorMessage: resultsController.errorMessage.value,
              onTapRetry: fetchResults,
            );
          }
          final results = resultsController.results.toList();
          return results.isEmpty
              ? const Center(
                  child: NoDataContainer(titleKey: noResultPublishedKey),
                )
              : Column(
                  children: List.generate(
                    results.length,
                    (index) => _buildResultDetailsContainer(
                      result: results[index],
                      index: index,
                      totalResults: results.length,
                    ),
                  ),
                );
        }),
      ),
    ),
  );
}

  //Online Result
Widget buildMySubjectsListContainer() {
  final subjectsController = Get.find<StudentSubjectsAndSlidersController>();
  final resultTabSelectionController = Get.find<ResultTabSelectionController>();

  return Obx(() {
    final resultState = resultTabSelectionController.state.value;

    return AssignmentsSubjectContainer(
      cubitAndState: "onlineResult",
      onTapSubject: (subjectId) {
        // Fetch student online Result according to respected subjectId
        resultTabSelectionController.changeResultFilterBySubjectId(subjectId);
        fetchOnlineResults();
      },
      selectedSubjectId: resultState.resultFilterBySubjectId,
      subjects: (widget.subjects != null)
          ? widget.subjects! // from parent
          : subjectsController.getSubjectsForAssignmentContainer(),
    );
  });
}


void fetchOnlineResults() {
  final resultOnlineController = Get.find<ResultsOnlineController>();
  final authController = Get.find<AuthController>();
  final resultTabSelectionController = Get.find<ResultTabSelectionController>();

  resultOnlineController.fetchResultsOnline(
    useParentApi: authController.isParent(),
    childId: widget.childId ?? 0,
    subjectId: resultTabSelectionController.state.value.resultFilterBySubjectId,
  );
}


  Widget _buildOnlineResultDetailsContainer({required ResultOnline result}) {
    return ListItemForOnlineExamAndOnlineResult(
      examStartingDate: result.examDate,
      examEndingDate: result.examDate,
      examName: result.examName,
      subjectName: result.subject.showType
          ? result.subject.subjectNameWithType
          : result.subject.name,
      totalMarks: result.totalMarks,
      marks: result.obtainedMarks,
      // isSubjectSelected: (context
      //             .ResultTabSelectionController();
      //             .state
      //             .resultFilterBySubjectId !=
      //         0)
      //     ? true
      //     : false,
      onItemTap: () {
        Navigator.of(context).pushNamed(
          Routes.resultOnline,
          arguments: {
            "examId": result.examId,
            "examName": result.examName,
            "subjectName": result.subject.showType
                ? result.subject.subjectNameWithType
                : result.subject.name,
            "childId": widget.childId,
          },
        );
      },
    );
  }

 Widget buildOnlineResults() {
  return Align(
    alignment: Alignment.topCenter,
    child: CustomRefreshIndicator(
      onRefreshCallback: fetchOnlineResults,
      displacment: UiUtils.getScrollViewTopPadding(
        context: context,
        appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage,
      ),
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
            SizedBox(
              height: MediaQuery.of(context).size.height * (0.035),
            ),
            Obx(() {
              final controller = Get.find<ResultsOnlineController>();
              if (controller.isLoading.value) {
                return Column(
                  children: List.generate(
                    UiUtils.defaultShimmerLoadingContentCount,
                    (index) => _buildResultDetailsShimmerLoadingContainer(),
                  ),
                );
              }
              if (controller.errorMessage.isNotEmpty) {
                return ErrorContainer(
                  errorMessageCode: controller.errorMessage.value,
                  errorMessage: controller.errorMessage.value,
                  onTapRetry: fetchOnlineResults,
                );
              }
              if (controller.results.isEmpty) {
                return const Center(
                  child: NoDataContainer(titleKey: noResultPublishedKey),
                );
              }
              return Column(
                children: [
                  for (final result in controller.results)
                    _buildOnlineResultDetailsContainer(result: result),
                  if (controller.fetchMoreResultsOnlineInProgress.value)
                    _buildResultDetailsShimmerLoadingContainer(),
                  if (controller.moreResultsOnlineFetchError.value)
                    Center(
                      child: CupertinoButton(
                        child:
                            Text(UiUtils.getTranslatedLabel(context, retryKey)),
                        onPressed: () => controller.fetchMoreResultsOnline(
                          useParentApi: Get.find<AuthController>().isParent(),
                          childId: widget.childId ?? 0,
                          subjectId: Get.find<ResultTabSelectionController>()
                              .state
                              .value
                              .resultFilterBySubjectId,
                        ),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    ),
  );
}


  @override
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentState = Get.find<ResultTabSelectionController>().state.value;

      return Stack(
        children: [
          // Check if the results are online or offline based on the observable state
          Get.find<ResultTabSelectionController>().isResultOnline()
              ? buildOnlineResults()
              : buildOfflineResults(),
          Align(
            alignment: Alignment.topCenter,
            child: _buildAppBar(currentState),
          ),
        ],
      );
    });
  }
}
