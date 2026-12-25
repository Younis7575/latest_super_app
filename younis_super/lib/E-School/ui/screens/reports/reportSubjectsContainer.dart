import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/studentSubjectAndSlidersCubit.dart';
import 'package:fuodz/E-School/data/models/subject.dart';
import 'package:fuodz/E-School/ui/widgets/customBackButton.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/ui/widgets/screenTopBackgroundContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoaders/subjectsShimmerLoadingContainer.dart';
import 'package:fuodz/E-School/ui/widgets/studentSubjectsContainer.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReportSubjectsContainer extends StatefulWidget {
  final int? childId;
  final List<Subject>? subjects;
  const ReportSubjectsContainer({Key? key, this.childId, this.subjects})
      : super(key: key);

  @override
  ReportSubjectsContainerState createState() => ReportSubjectsContainerState();

  static Route route(RouteSettings routeSettings) {
    final arguments = routeSettings.arguments as Map<String, dynamic>;
    return CupertinoPageRoute(
      builder: (_) => ReportSubjectsContainer(
        childId: arguments['childId'],
        subjects: arguments['subjects'],
      ),
    );
  }
}

class ReportSubjectsContainerState extends State<ReportSubjectsContainer> {
  List<Subject>? subjects;

  @override
  void initState() {
    super.initState();
    if (widget.subjects != null) subjects = List.from(widget.subjects!);
  }

  Widget _buildAppBar() {
  // Get the instance of AuthController
  final AuthController authController = Get.find<AuthController>();

  return ScreenTopBackgroundContainer(
    padding: EdgeInsets.zero,
    heightPercentage: UiUtils.appBarSmallerHeightPercentage,
    child: Stack(
      children: [
        // Use Obx to reactively listen to the isParent property
        Obx(() {
          return authController.isParent()
              ? CustomBackButton(
                  topPadding: MediaQuery.of(context).padding.top +
                      UiUtils.appBarContentTopPadding,
                )
              : const SizedBox.shrink();
        }),
        Align(
          child: Text(
            UiUtils.getTranslatedLabel(context, subjectsKey),
            style: TextStyle(
              color: Theme.of(context).scaffoldBackgroundColor,
              fontSize: UiUtils.screenTitleFontSize,
            ),
          ),
        ),
      ],
    ),
  );
}


  Widget _buildMySubjects() {
  // Get instances of the necessary controllers
  final AuthController authController = Get.find<AuthController>();
  final StudentSubjectsAndSlidersController subjectsController = Get.find<StudentSubjectsAndSlidersController>();

  // Remove blank subject entry for parents
  if (authController.isParent() && subjects != null) {
    subjects!.removeWhere((element) => element.id == 0);
  }

  return SingleChildScrollView(
    padding: EdgeInsets.only(
      top: UiUtils.getScrollViewTopPadding(
        context: context,
        appBarHeightPercentage: UiUtils.appBarSmallerHeightPercentage,
      ),
    ),
    child: Obx(() {
      // Use Obx to reactively listen to state changes
      if (authController.isParent()) {
        return StudentSubjectsContainer(
          subjects: subjects!,
          subjectsTitleKey: '', // already shown in title
          childId: widget.childId,
          showReport: true,
        );
      } else {
        // Access the state directly from the subjects controller
        final state = subjectsController.state.value;

        if (state is StudentSubjectsAndSlidersFetchSuccess) {
          return StudentSubjectsContainer(
            subjects: subjectsController.getSubjects(),
            subjectsTitleKey: '', // already shown in title
            childId: authController.getStudentDetails().id,
            showReport: true,
          );
        } else if (state is StudentSubjectsAndSlidersFetchFailure) {
          return Center(
            child: ErrorContainer(
              errorMessageCode: state.errorMessage,
              onTapRetry: () {
                subjectsController.fetchSubjectsAndSliders();
              },
              errorMessage: 'Error occurred',
            ),
          );
        } else {
          return Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.025,
              ),
              const SubjectsShimmerLoadingContainer(),
            ],
          );
        }
      }
    }),
  );
}


  @override
 @override
Widget build(BuildContext context) {
  // Get the instance of the AuthController
  final AuthController authController = Get.find<AuthController>();

  return Scaffold(
    body: Stack(
      children: [
        _buildMySubjects(),
        Align(
          alignment: Alignment.topCenter,
          child: _buildAppBar(),
        ),
      ],
    ),
  );
}

}
