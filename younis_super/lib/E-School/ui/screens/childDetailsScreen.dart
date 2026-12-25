import 'package:fuodz/E-School/Controller/studentSubjectsCubit.dart';
import 'package:fuodz/E-School/app/routes.dart';
import 'package:fuodz/E-School/data/models/student.dart';
import 'package:fuodz/E-School/data/repositories/parentRepository.dart';
import 'package:fuodz/E-School/ui/widgets/borderedProfilePictureContainer.dart';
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
import 'package:nb_utils/nb_utils.dart';

class ChildDetailsScreen extends StatelessWidget {
  final Student student;

  const ChildDetailsScreen({Key? key, required this.student}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ChildSubjectsController controller = Get.put(ChildSubjectsController(ParentRepository()));

    // Fetch child subjects on init
    Future.delayed(Duration.zero, () {
      controller.fetchChildSubjects(student.id);
    });

    return Scaffold(
      body: Stack(
        children: [
          _buildSubjectsAndInformationsContainer(controller),
          _buildAppBar(controller),
        ],
      ),
    );
  }

  Widget _buildAppBar(ChildSubjectsController controller) {
    final MediaQueryData mediaQuery = MediaQuery.of(Get.context!);
    final double appBarHeight = mediaQuery.size.width * 0.6;

    return Align(
      alignment: Alignment.topCenter,
      child: ScreenTopBackgroundContainer(
        padding: EdgeInsets.zero,
        heightPercentage: UiUtils.appBarBiggerHeightPercentage,
        child: LayoutBuilder(
          builder: (context, boxConstraints) {
            return Stack(
              children: [
                // Bordered circles
                PositionedDirectional(
                  top: appBarHeight * -0.15,
                  start: appBarHeight * -0.225,
                  child: _buildBorderedCircle(context, appBarHeight),
                ),
                // Bottom fill circle
                PositionedDirectional(
                  bottom: appBarHeight * -0.15,
                  end: appBarHeight * -0.15,
                  child: _buildBottomCircle(context, appBarHeight),
                ),
                CustomBackButton(
                  topPadding: mediaQuery.padding.top + UiUtils.appBarContentTopPadding,
                ),
                _buildAppBarContent(boxConstraints),
                _buildMoreOptionsButton(controller),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBorderedCircle(BuildContext context, double appBarHeight) {
    return Container(
      padding: const EdgeInsetsDirectional.only(end: 20.0, bottom: 20.0),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.1)),
        shape: BoxShape.circle,
      ),
      width: appBarHeight * 0.6,
      height: appBarHeight * 0.6,
    );
  }

  Widget _buildBottomCircle(BuildContext context, double appBarHeight) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      width: appBarHeight * 0.4,
      height: appBarHeight * 0.4,
    );
  }

  Widget _buildAppBarContent(BoxConstraints boxConstraints) {
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.of(Get.context!).padding.top + UiUtils.appBarContentTopPadding,
          left: 10,
          right: 10.0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: boxConstraints.maxHeight * 0.045),
            Text(
              Get.find<ChildSubjectsController>().student.getFullName(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Theme.of(Get.context!).scaffoldBackgroundColor,
                fontWeight: FontWeight.w500,
                fontSize: 15.0,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: boxConstraints.maxHeight * 0.0125),
            Text(
              "${UiUtils.getTranslatedLabel(Get.context!, classKey)} - ${Get.find<ChildSubjectsController>().student.classSectionName}",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Theme.of(Get.context!).scaffoldBackgroundColor,
                fontWeight: FontWeight.w500,
                fontSize: 11.0,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreOptionsButton(ChildSubjectsController controller) {
    return Obx(() {
      if (controller.state.value is ChildSubjectsFetchSuccess) {
        return Align(
          alignment: AlignmentDirectional.topEnd,
          child: IconButton(
            color: Theme.of(Get.context!).colorScheme.background,
            padding: EdgeInsets.only(top: MediaQuery.of(Get.context!).padding.top + UiUtils.appBarContentTopPadding),
            onPressed: () {
              UiUtils.rootNavigatorKey.currentState?.pushNamed(
                Routes.parentMenu,
                arguments: {
                  "student": controller.student,
                  "subjectsForFilter": controller.getSubjectsForAssignmentContainer(),
                },
              );
            },
            icon: const Icon(Icons.more_vert),
          ),
        );
      }
      return SizedBox.shrink(); // Use shrink for an empty widget
    });
  }

  Widget _buildSubjectsAndInformationsContainer(ChildSubjectsController controller) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        top: UiUtils.getScrollViewTopPadding(context: Get.context!, appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage),
      ),
      child: Obx(() {
        final state = controller.state.value;

        if (state is ChildSubjectsFetchSuccess) {
          return Column(
            children: [
              StudentSubjectsContainer(
                subjects: controller.getSubjects(),
                subjectsTitleKey: subjectsKey,
                childId: controller.student.id,
              ),
              SizedBox(height: MediaQuery.of(Get.context!).size.height * 0.025),
            ],
          );
        } else if (state is ChildSubjectsFetchFailure) {
          return Center(
            child: ErrorContainer(
              errorMessageCode: errorMessage,
              onTapRetry: () {
                controller.fetchChildSubjects(controller.student.id);
              }, errorMessage: "Error",
            ),
          );
        }
        return Column(
          children: [
            SizedBox(height: MediaQuery.of(Get.context!).size.height * 0.025),
            const SubjectsShimmerLoadingContainer(),
          ],
        );
      }),
    );
  }

  // static Route route(RouteSettings routeSettings) {}

  // static Route route(RouteSettings routeSettings) {}

  // static Route route(RouteSettings routeSettings) {}
}
