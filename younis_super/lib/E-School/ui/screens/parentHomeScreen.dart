import 'package:fuodz/E-School/Controller/appConfigurationCubit.dart';
import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/noticeBoardCubit.dart';
import 'package:fuodz/E-School/app/routes.dart';
import 'package:fuodz/E-School/Controller/slidersCubit.dart';
import 'package:fuodz/E-School/data/models/student.dart';
import 'package:fuodz/E-School/data/repositories/systemInfoRepository.dart';
import 'package:fuodz/E-School/ui/widgets/appUnderMaintenanceContainer.dart';
import 'package:fuodz/E-School/ui/widgets/customShimmerContainer.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/ui/widgets/screenTopBackgroundContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoaders/announcementShimmerLoadingContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoadingContainer.dart';
import 'package:fuodz/E-School/ui/widgets/slidersContainer.dart';
import 'package:fuodz/E-School/utils/animationConfiguration.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/notificationUtility.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({Key? key}) : super(key: key);

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();

  static Route route(RouteSettings routeSettings) {
    return CupertinoPageRoute(
      builder: (_) {
        Get.put(SlidersController(SystemRepository()));
        return const ParentHomeScreen();
      },
    );
  }
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  @override
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      Get.find<SlidersController>().fetchSliders();
      // Push notifications are handled by the super app.
      Get.find<NoticeBoardController>()
          .fetchNoticeBoardDetails(useParentApi: true);
    });
  }

  Widget _buildAppBar() {
    return Align(
      alignment: Alignment.topCenter,
      child: ScreenTopBackgroundContainer(
        padding: EdgeInsets.zero,
        heightPercentage: UiUtils.appBarMediumtHeightPercentage,
        child: LayoutBuilder(
          builder: (context, boxConstraints) {
            return Stack(
              children: [
                //Bordered circles
                PositionedDirectional(
                  top: MediaQuery.of(context).size.width * (-0.2),
                  start: MediaQuery.of(context).size.width * (-0.225),
                  child: Container(
                    padding: const EdgeInsetsDirectional.only(
                        end: 20.0, bottom: 20.0),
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
                      end: boxConstraints.maxWidth * (0.02),
                      start: boxConstraints.maxWidth * (0.075),
                      bottom: boxConstraints.maxHeight * (0.21),
                    ),
                    child: Row(
                      children: [
                        // BorderedProfilePictureContainer(
                        //   onTap: () {
                        //     Navigator.of(context)
                        //         .pushNamed(Routes.parentProfile);
                        //   },
                        //   boxConstraints: boxConstraints,
                        //   imageUrl: context
                        //       .read<AuthCubit>()
                        //       .getParentDetails()
                        //       .image,
                        // ),
                        SizedBox(
                          width: boxConstraints.maxWidth * (0.04),
                        ),
                        Row(
                          children: [
                            SizedBox(
                              width: boxConstraints.maxWidth * (0.5),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    Get.find<AuthController>()
                                        .getParentDetails()
                                        .getFullName(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.w500,
                                      color: Theme.of(context)
                                          .scaffoldBackgroundColor,
                                    ),
                                  ),
                                  Text(
                                    Get.find<AuthController>()
                                        .getParentDetails()
                                        .email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w400,
                                      color: Theme.of(context)
                                          .scaffoldBackgroundColor,
                                    ),
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                        const Spacer(),
                        IconButton(
                          iconSize: 20,
                          color: Theme.of(context).scaffoldBackgroundColor,
                          onPressed: () {
                            Navigator.of(context).pushNamed(Routes.settings);
                            // context.read<AuthCubit>().signOut();
                            // Navigator.of(context)
                            //     .pushReplacementNamed(Routes.auth);
                          },
                          icon: const Icon(Icons.settings),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildChildDetailsContainer({
    required double width,
    required Student student,
  }) {
    return Animate(
      effects: customItemZoomAppearanceEffects(),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.of(context)
              .pushNamed(Routes.studentDetails, arguments: student);
        },
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          width: width,
          height: 150,
          child: LayoutBuilder(
            builder: (context, boxConstraints) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5.0),
                      child: Column(
                        children: [
                          SizedBox(
                            height: boxConstraints.maxHeight * (0.125),
                          ),
                          // BorderedProfilePictureContainer(
                          //   onTap: () {
                          //     Navigator.of(context).pushNamed(
                          //       Routes.studentDetails,
                          //       arguments: student,
                          //     );
                          //   },
                          //   heightAndWidthPercentage: 0.3,
                          //   boxConstraints: boxConstraints,
                          //   imageUrl: student.image,
                          // ),
                          SizedBox(
                            height: boxConstraints.maxHeight * (0.075),
                          ),
                          Text(
                            student.getFullName(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 14.0,
                            ),
                          ),
                          SizedBox(
                            height: boxConstraints.maxHeight * (0.025),
                          ),
                          Text(
                            "${UiUtils.getTranslatedLabel(context, classKey)} - ${student.classSectionName}",
                            style: TextStyle(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    bottom: -15,
                    start: (boxConstraints.maxWidth * 0.5) - 15,
                    child: Container(
                      alignment: Alignment.center,
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context)
                                .colorScheme
                                .secondary
                                .withOpacity(0.3),
                            offset: const Offset(0, 5),
                            blurRadius: 20,
                          )
                        ],
                        shape: BoxShape.circle,
                        color: Theme.of(context).scaffoldBackgroundColor,
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios,
                        color: Theme.of(context).colorScheme.primary,
                        size: 18,
                      ),
                    ),
                  )
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildChildDetailsShimmerLoadingContainer({
    required double width,
  }) {
    return SizedBox(
      width: width,
      height: 150,
      child: LayoutBuilder(
        builder: (context, boxConstraints) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5.0),
                child: Column(
                  children: [
                    SizedBox(
                      height: boxConstraints.maxHeight * (0.125),
                    ),
                    ShimmerLoadingContainer(
                      child: CustomShimmerContainer(
                        height: boxConstraints.maxHeight * (0.3),
                        width: boxConstraints.maxHeight * (0.3),
                        borderRadius: boxConstraints.maxHeight * (0.15),
                      ),
                    ),
                    SizedBox(
                      height: boxConstraints.maxHeight * (0.075),
                    ),
                    ShimmerLoadingContainer(
                      child: CustomShimmerContainer(
                        width: boxConstraints.maxWidth * (0.6),
                        height:
                            UiUtils.shimmerLoadingContainerDefaultHeight - 1,
                      ),
                    ),
                    SizedBox(
                      height: boxConstraints.maxHeight * (0.05),
                    ),
                    ShimmerLoadingContainer(
                      child: CustomShimmerContainer(
                        width: boxConstraints.maxWidth * (0.4),
                        height:
                            UiUtils.shimmerLoadingContainerDefaultHeight - 2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildChildrenContainer() {
    return Padding(
      padding: EdgeInsets.only(
        left: MediaQuery.of(context).size.width * (0.075),
        right: MediaQuery.of(context).size.width * (0.075),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              UiUtils.getTranslatedLabel(context, myChildrenKey),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.secondary,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          LayoutBuilder(
            builder: (context, boxConstraints) {
              return Wrap(
                spacing: boxConstraints.maxWidth * 0.1,
                runSpacing: 32.5,
                children: Get.find<AuthController>()
                    .getParentDetails()
                    .children
                    .map(
                      (student) => _buildChildDetailsContainer(
                        width: boxConstraints.maxWidth * 0.45,
                        student: student,
                      ),
                    )
                    .toList(),
              );
            },
          )
        ],
      ),
    );
  }

  Widget _buildChildrenShimmerLoadingContainer() {
    return LayoutBuilder(
      builder: (context, boxConstraints) {
        return Wrap(
          spacing: boxConstraints.maxWidth * (0.1),
          runSpacing: 32.5,
          children: Get.find<AuthController>()
              .getParentDetails()
              .children
              .map(
                (student) => _buildChildDetailsShimmerLoadingContainer(
                  width: boxConstraints.maxWidth * (0.45),
                ),
              )
              .toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appConfigController = Get.find<AppConfigurationController>();
    final slidersController = Get.find<SlidersController>();

    return Scaffold(
      body: appConfigController.appUnderMaintenance()
          ? const AppUnderMaintenanceContainer()
          : Stack(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      top: UiUtils.getScrollViewTopPadding(
                        context: context,
                        appBarHeightPercentage:
                            UiUtils.appBarMediumtHeightPercentage,
                      ),
                    ),
                    child: Obx(() {
                      if (slidersController.state is SlidersFetchSuccess) {
                        return Column(
                          children: [
                            SlidersContainer(
                                sliders: (slidersController.state
                                        as SlidersFetchSuccess)
                                    .sliders),
                            SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.025,
                            ),
                            _buildChildrenContainer(),
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.05,
                            ),
                            // const LatestNoticesContainer()
                          ],
                        );
                      } else if (slidersController.state
                          is SlidersFetchFailure) {
                        return Center(
                          child: ErrorContainer(
                            errorMessageCode:
                                (slidersController.state as SlidersFetchFailure)
                                    .errorMessage,
                            onTapRetry: () {
                              slidersController.fetchSliders();
                            },
                            errorMessage: "Error",
                          ),
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerLoadingContainer(
                            child: CustomShimmerContainer(
                              margin: EdgeInsets.symmetric(
                                horizontal:
                                    MediaQuery.of(context).size.width * 0.075,
                              ),
                              width: MediaQuery.of(context).size.width,
                              borderRadius: 25,
                              height: MediaQuery.of(context).size.height *
                                  UiUtils.appBarBiggerHeightPercentage,
                            ),
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.075,
                          ),
                          _buildChildrenShimmerLoadingContainer(),
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.025,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal:
                                  MediaQuery.of(context).size.width * 0.075,
                            ),
                            child: Column(
                              children: List.generate(3, (index) => index)
                                  .map((e) =>
                                      const AnnouncementShimmerLoadingContainer())
                                  .toList(),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
                _buildAppBar(),
              ],
            ),
    );
  }
}
