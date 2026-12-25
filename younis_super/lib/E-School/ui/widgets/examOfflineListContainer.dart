import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/examDetailsCubit.dart';
import 'package:fuodz/E-School/app/routes.dart';
import 'package:fuodz/E-School/data/models/exam.dart';
import 'package:fuodz/E-School/ui/widgets/customRefreshIndicator.dart';
import 'package:fuodz/E-School/ui/widgets/customShimmerContainer.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/ui/widgets/examsFilterContainer.dart';
import 'package:fuodz/E-School/ui/widgets/listItemForExamAndResult.dart';
import 'package:fuodz/E-School/ui/widgets/noDataContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoadingContainer.dart';
import 'package:fuodz/E-School/utils/constants.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExamOfflineListContainer extends StatefulWidget {
  final int? childId;

  const ExamOfflineListContainer({Key? key, this.childId}) : super(key: key);

  @override
  State<ExamOfflineListContainer> createState() =>
      _ExamOfflineListContainerState();
}

class _ExamOfflineListContainerState extends State<ExamOfflineListContainer> {
  final AuthController authController = Get.find();
  final ExamDetailsController examDetailsController = Get.find();
  String currentlySelectedExamFilter = allExamsKey;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, fetchExamsList);
  }

  void fetchExamsList() {
    examDetailsController.fetchStudentExamsList(
      useParentApi: authController.isParent(),
      childId: widget.childId,
      examStatus: examFilters.indexOf(currentlySelectedExamFilter),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomRefreshIndicator(
      displacment: UiUtils.getScrollViewTopPadding(
        context: context,
        appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage,
      ),
      onRefreshCallback: fetchExamsList,
      child: SingleChildScrollView(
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
            // Filter
            ExamFiltersContainer(
              onTapSubject: (examFilterIndex) {
                setState(() {
                  currentlySelectedExamFilter = examFilters[examFilterIndex];
                });
                fetchExamsList();
              },
              selectedExamFilterIndex: examFilters.indexOf(currentlySelectedExamFilter),
            ),
            Obx(() {
              if (examDetailsController.state.value is ExamDetailsFetchSuccess) {
                final examList = (examDetailsController.state.value as ExamDetailsFetchSuccess).examList;
                return Align(
                  alignment: Alignment.topCenter,
                  child: examList.isEmpty
                      ? const NoDataContainer(titleKey: noExamsFoundKey)
                      : Column(
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * (0.035),
                            ),
                            _buildExamList(examList),
                          ],
                        ),
                );
              }
              if (examDetailsController.state.value is ExamDetailsFetchFailure) {
                final errorMessage = (examDetailsController.state.value as ExamDetailsFetchFailure).errorMessage;
                return ErrorContainer(
                  errorMessageCode: errorMessage,
                  onTapRetry: fetchExamsList, errorMessage: "Error",
                );
              }
              return _buildExamLoading();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildExamList(List<Exam> examList) {
    return SingleChildScrollView(
      child: Align(
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(
            examList.length,
            (index) => ListItemForExamAndResult(
              index: index,
              examStartingDate: examList[index].examStartingDate!,
              examName: examList[index].examName!,
              resultPercentage: 0,
              resultGrade: '',
              onItemTap: () {
                if (examList[index].examStartingDate!.isEmpty) {
                  UiUtils.showCustomSnackBar(
                    context: context,
                    errorMessage: UiUtils.getTranslatedLabel(
                      context,
                      noExamTimeTableFoundKey,
                    ),
                    backgroundColor: UiUtils.getColorScheme(context).error,
                  );
                  return;
                }
                Navigator.of(context).pushNamed(
                  Routes.examTimeTable,
                  arguments: {
                    'examID': examList[index].examID,
                    'examName': examList[index].examName.toString(),
                    'childID': widget.childId
                  },
                );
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
}
