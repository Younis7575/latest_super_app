import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/noticeBoardCubit.dart';
import 'package:fuodz/E-School/app/routes.dart';
import 'package:fuodz/E-School/Controller/studentSubjectAndSlidersCubit.dart';
import 'package:fuodz/E-School/ui/widgets/borderedProfilePictureContainer.dart';
import 'package:fuodz/E-School/ui/widgets/customShimmerContainer.dart';
import 'package:fuodz/E-School/ui/widgets/customShowCaseWidget.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/ui/widgets/screenTopBackgroundContainer.dart';
import 'package:fuodz/E-School/ui/widgets/latestNoticesContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoaders/subjectsShimmerLoadingContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoadingContainer.dart';
import 'package:fuodz/E-School/ui/widgets/slidersContainer.dart';
import 'package:fuodz/E-School/ui/widgets/studentSubjectsContainer.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
class HomeContainer extends StatefulWidget {
  //Need this flag in order to show the homeContainer
  //in background when bottom menu is open

  //If it is just for background showing purpose then it will not reactive or not making any api call
  final bool isForBottomMenuBackground;
  const HomeContainer({Key? key, required this.isForBottomMenuBackground})
      : super(key: key);

  @override
  State<HomeContainer> createState() => _HomeContainerState();
}

class _HomeContainerState extends State<HomeContainer> {
  final GlobalKey _profilePictureNavigationShowCaseGlobalKey = GlobalKey();

  

@override
void initState() {
  super.initState();
  if (!widget.isForBottomMenuBackground) {
    Future.delayed(Duration.zero, () {
      // Fetch the StudentSubjectsAndSlidersController and call the method
      Get.find<StudentSubjectsAndSlidersController>().fetchSubjectsAndSliders();

      // Fetch the NoticeBoardController and call the method
      Get.find<NoticeBoardController>().fetchNoticeBoardDetails(useParentApi: false);
    });
  }
}

  Widget _buildTopProfileContainer(BuildContext context) {
    return ScreenTopBackgroundContainer(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, boxConstraints) {
          return Stack(
            children: [
              //Bordered circles
              PositionedDirectional(
                top: MediaQuery.of(context).size.width * (-0.15),
                start: MediaQuery.of(context).size.width * (-0.225),
                child: Container(
                  padding:
                      const EdgeInsetsDirectional.only(end: 20.0, bottom: 20.0),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context)
                          .scaffoldBackgroundColor
                          .withOpacity(0.1),
                    ),
                    shape: BoxShape.circle,
                  ),
                  width: MediaQuery.of(context).size.width * (0.6),
                  height: MediaQuery.of(context).size.width * (0.6),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context)
                            .scaffoldBackgroundColor
                            .withOpacity(0.1),
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),

              //bottom fill circle
              PositionedDirectional(
                bottom: MediaQuery.of(context).size.width * (-0.15),
                end: MediaQuery.of(context).size.width * (-0.15),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .scaffoldBackgroundColor
                        .withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  width: MediaQuery.of(context).size.width * (0.4),
                  height: MediaQuery.of(context).size.width * (0.4),
                ),
              ),

              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  margin: EdgeInsetsDirectional.only(
                    start: boxConstraints.maxWidth * (0.075),
                    bottom: boxConstraints.maxHeight * (0.2),
                  ),
                 child: Row(
  children: [
    widget.isForBottomMenuBackground
        ? BorderedProfilePictureContainer(
            boxConstraints: boxConstraints,
            imageUrl: Get.find<AuthController>().getStudentDetails().image,
          )
        : CustomShowCaseWidget(
            shapeBorder: const CircleBorder(),
            globalKey: _profilePictureNavigationShowCaseGlobalKey,
            description: "Tap to view profile",
            child: BorderedProfilePictureContainer(
              boxConstraints: boxConstraints,
              onTap: () {
                Navigator.of(context).pushNamed(
                  Routes.studentProfile,
                  arguments: Get.find<AuthController>().getStudentDetails(),
                );
              },
              imageUrl: Get.find<AuthController>().getStudentDetails().image,
            ),
          ),
    SizedBox(
      width: boxConstraints.maxWidth * 0.05,
    ),
    Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Get.find<AuthController>().getStudentDetails().getFullName(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
          Row(
            children: [
              Flexible(
                child: Text(
                  "${UiUtils.getTranslatedLabel(context, classKey)} : ${Get.find<AuthController>().getStudentDetails().classSectionName}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w400,
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
                ),
              ),
              const SizedBox(
                width: 10.0,
              ),
              Container(
                width: 1.5,
                height: 12.0,
                color: Theme.of(context).scaffoldBackgroundColor,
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
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    )
  ],
),

                ),
              ),
            ],
          );
        },
      ),
    );
  }

Widget _buildAdvertisemntSliders() {
  final sliders = Get.find<StudentSubjectsAndSlidersController>().getSliders();
  return SlidersContainer(sliders: sliders);
}

Widget _buildSlidersSubjectsAndLatestNotcies() {
  final controller = Get.find<StudentSubjectsAndSlidersController>();
  return Obx(
    () {
      // Check for fetch success state
      if (controller.state.value is StudentSubjectsAndSlidersFetchSuccess) {
        final state = controller.state.value as StudentSubjectsAndSlidersFetchSuccess;

        // Navigate if there are no elective subjects
        if (!widget.isForBottomMenuBackground &&
            state.electiveSubjects.isEmpty &&
            state.doesClassHaveElectiveSubjects) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
              Navigator.of(context).pushNamed(Routes.selectSubjects);
            }
          });
        }

        return RefreshIndicator(
          displacement: UiUtils.getScrollViewTopPadding(
            context: context,
            appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage,
          ),
          color: Theme.of(context).colorScheme.primary,
          onRefresh: () async {
            await controller.fetchSubjectsAndSliders();
            await Get.find<NoticeBoardController>().fetchNoticeBoardDetails(useParentApi: false);
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              top: UiUtils.getScrollViewTopPadding(
                context: context,
                appBarHeightPercentage: UiUtils.appBarBiggerHeightPercentage,
              ),
              bottom: UiUtils.getScrollViewBottomPadding(context),
            ),
            child: Column(
              children: [
                _buildAdvertisemntSliders(),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.025,
                ),
                StudentSubjectsContainer(
                  subjects: controller.getSubjects(),
                  subjectsTitleKey: mySubjectsKey,
                  animate: !widget.isForBottomMenuBackground,
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.025,
                ),
                LatestNoticiesContainer(
                  animate: !widget.isForBottomMenuBackground,
                ),
              ],
            ),
          ),
        );
      }

      // Handle fetch failure state
      if (controller.state.value is StudentSubjectsAndSlidersFetchFailure) {
        return Center(
          child: ErrorContainer(
            onTapRetry: () {
              controller.fetchSubjectsAndSliders();
            },
            errorMessageCode: (controller.state.value as StudentSubjectsAndSlidersFetchFailure).errorMessage,
            errorMessage: 'error',
          ),
        );
      }

      // Loading state can be handled here if needed
      return Center(child: CircularProgressIndicator());
    },
  );
}


  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: _buildSlidersSubjectsAndLatestNotcies(),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: _buildTopProfileContainer(context),
        ),
      ],
    );
  }
}
