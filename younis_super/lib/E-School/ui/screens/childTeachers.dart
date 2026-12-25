
import 'package:fuodz/E-School/Controller/childTeachersCubit.dart';
import 'package:fuodz/E-School/data/models/teacher.dart';
import 'package:fuodz/E-School/data/repositories/parentRepository.dart';
import 'package:fuodz/E-School/ui/widgets/customAppbar.dart';
import 'package:fuodz/E-School/ui/widgets/customShimmerContainer.dart';
import 'package:fuodz/E-School/ui/widgets/noDataContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoadingContainer.dart';
import 'package:fuodz/E-School/utils/animationConfiguration.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ChildTeachersScreen extends StatelessWidget {
  final int childId;
  const ChildTeachersScreen({Key? key, required this.childId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ChildTeachersController controller = Get.put(ChildTeachersController(ParentRepository(), childId));

    return Scaffold(
      body: Stack(
        children: [
          Obx(() {
            if (controller.isLoading.value) {
              return _buildLoadingContent();
            }
            if (controller.teachers.isEmpty) {
              return const NoDataContainer(titleKey: noTeachersFoundKey);
            }
            return _buildTeachersList(controller.teachers);
          }),
          Align(
            alignment: Alignment.topCenter,
            child: CustomAppBar(
              title: UiUtils.getTranslatedLabel(context, teachersKey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeachersList(List<Teacher> teachers) {
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: UiUtils.getScrollViewTopPadding(
            context: Get.context!,
            appBarHeightPercentage: UiUtils.appBarSmallerHeightPercentage,
          ),
        ),
        child: SizedBox(
          width: MediaQuery.of(Get.context!).size.width,
          child: Column(
            children: List.generate(
              teachers.length,
              (index) => Animate(
                effects: listItemAppearanceEffects(
                  itemIndex: index,
                  totalLoadedItems: teachers.length,
                ),
                child: _buildTeacherDetailsContainer(teachers[index]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTeacherDetailsContainer(Teacher teacher) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      height: 80,
      width: MediaQuery.of(Get.context!).size.width * (0.85),
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            offset: const Offset(2.5, 2.5),
            blurRadius: 10,
            color: Theme.of(Get.context!).colorScheme.secondary.withOpacity(0.15),
          )
        ],
        color: Theme.of(Get.context!).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(15),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
      child: LayoutBuilder(
        builder: (context, boxConstraints) {
          return Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Theme.of(Get.context!).colorScheme.primary,
                ),
                margin: const EdgeInsets.symmetric(vertical: 5),
                width: boxConstraints.maxWidth * (0.25),
                height: double.maxFinite,
                // child: CustomUserProfileImageWidget(
                //   profileUrl: teacher.profileUrl,
                //   radius: BorderRadius.circular(10),
                // ),
              ),
              SizedBox(
                width: boxConstraints.maxWidth * (0.05),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${teacher.firstName} ${teacher.lastName}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      teacher.subjectName,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(
                      height: boxConstraints.maxHeight * (0.025),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.call,
                            size: 12,
                            color: Theme.of(Get.context!).colorScheme.onBackground,
                          ),
                        ),
                        SizedBox(
                          width: boxConstraints.maxWidth * (0.025),
                        ),
                        Text(
                          teacher.mobile,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(Get.context!).colorScheme.onBackground,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              )
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoadingContent() {
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: UiUtils.getScrollViewTopPadding(
            context: Get.context!,
            appBarHeightPercentage: UiUtils.appBarSmallerHeightPercentage,
          ),
        ),
        child: Column(
          children: List.generate(
            UiUtils.defaultShimmerLoadingContentCount,
            (index) => _buildTeacherDetailsShimmerLoadingContainer(),
          ),
        ),
      ),
    );
  }

  Widget _buildTeacherDetailsShimmerLoadingContainer() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      height: 80,
      width: MediaQuery.of(Get.context!).size.width * (0.85),
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
      child: LayoutBuilder(
        builder: (context, boxConstraints) {
          return Row(
            children: [
              ShimmerLoadingContainer(
                child: CustomShimmerContainer(
                  margin: const EdgeInsets.symmetric(vertical: 7.5),
                  width: boxConstraints.maxWidth * (0.25),
                  height: 70,
                ),
              ),
              SizedBox(
                width: boxConstraints.maxWidth * (0.05),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ShimmerLoadingContainer(
                    child: CustomShimmerContainer(
                      margin: const EdgeInsets.only(bottom: 5.0),
                      width: boxConstraints.maxWidth * (0.55),
                    ),
                  ),
                  ShimmerLoadingContainer(
                    child: CustomShimmerContainer(
                      margin: const EdgeInsets.only(bottom: 10.0),
                      width: boxConstraints.maxWidth * (0.45),
                    ),
                  ),
                  ShimmerLoadingContainer(
                    child: CustomShimmerContainer(
                      width: boxConstraints.maxWidth * (0.35),
                    ),
                  ),
                ],
              )
            ],
          );
        },
      ),
    );
  }

  // static Route route(RouteSettings routeSettings) {}

  // static Route route(RouteSettings routeSettings) {}

  // static Route route(RouteSettings routeSettings) {}
}
