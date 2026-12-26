import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/E-School/app/routes.dart';
import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/subjectLessonsCubit.dart';
import 'package:fuodz/E-School/data/models/lesson.dart';
import 'package:fuodz/E-School/ui/widgets/customShimmerContainer.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/ui/widgets/noDataContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoadingContainer.dart';
import 'package:fuodz/E-School/utils/animationConfiguration.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

class ChaptersContainer extends StatefulWidget {
  final int subjectId;
  final int? childId;
  const ChaptersContainer({Key? key, required this.subjectId, this.childId})
      : super(key: key);

  @override
  State<ChaptersContainer> createState() => _ChaptersContainerState();
}

class _ChaptersContainerState extends State<ChaptersContainer> {
  Widget _buildChapterDetailsContainer({required Lesson lesson}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: InkWell(
        borderRadius: BorderRadius.circular(10.0),
        onTap: () {
          Navigator.of(context).pushNamed(
            Routes.chapterDetails,
            arguments: {"lesson": lesson, "childId": widget.childId},
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
          decoration: ShapeDecoration(color: Theme.of(context).colorScheme.background, shape: CutBorder(cut: 9)),
          width: MediaQuery.of(context).size.width * (0.85),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                UiUtils.getTranslatedLabel(context, chapterNameKey),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onBackground,
                  fontWeight: FontWeight.w400,
                  fontSize: 12.0,
                ),
                textAlign: TextAlign.start,
              ),
              const SizedBox(
                height: 2.5,
              ),
              Text(
                lesson.name,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.0,
                ),
                textAlign: TextAlign.start,
              ),
              const SizedBox(
                height: 15,
              ),
              Text(
                UiUtils.getTranslatedLabel(context, chapterDescriptionKey),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onBackground,
                  fontWeight: FontWeight.w400,
                  fontSize: 12.0,
                ),
                textAlign: TextAlign.start,
              ),
              const SizedBox(
                height: 2.5,
              ),
              Text(
                lesson.description,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.0,
                ),
                textAlign: TextAlign.start,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChapterDetailsShimmerContainer() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
        width: MediaQuery.of(context).size.width * (0.85),
        child: LayoutBuilder(
          builder: (context, boxConstraints) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerLoadingContainer(
                  child: CustomShimmerContainer(
                    margin: EdgeInsetsDirectional.only(
                      end: boxConstraints.maxWidth * (0.7),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                ShimmerLoadingContainer(
                  child: CustomShimmerContainer(
                    margin: EdgeInsetsDirectional.only(
                      end: boxConstraints.maxWidth * (0.5),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
                ShimmerLoadingContainer(
                  child: CustomShimmerContainer(
                    margin: EdgeInsetsDirectional.only(
                      end: boxConstraints.maxWidth * (0.7),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 5,
                ),
                ShimmerLoadingContainer(
                  child: CustomShimmerContainer(
                    margin: EdgeInsetsDirectional.only(
                      end: boxConstraints.maxWidth * (0.5),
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

  @override
  Widget build(BuildContext context) {
    final subjectLessonsController = Get.find<SubjectLessonsController>();

    return Obx(() {
      final state =
          subjectLessonsController.state.value; // Accessing the current state

      if (state is SubjectLessonsFetchSuccess) {
        return state.lessons.isEmpty
            ? const NoDataContainer(titleKey: noChaptersKey)
            : Column(
                children: List.generate(
                  state.lessons.length,
                  (index) => Animate(
                    effects: listItemAppearanceEffects(
                      itemIndex: index,
                      totalLoadedItems: state.lessons.length,
                    ),
                    child: _buildChapterDetailsContainer(
                      lesson: state.lessons[index],
                    ),
                  ),
                ),
              );
      }
      if (state is SubjectLessonsFetchFailure) {
        return ErrorContainer(
          errorMessageCode: state.errorMessage,
          onTapRetry: () {
            subjectLessonsController.fetchSubjectLessons(
              subjectId: widget.subjectId,
              useParentApi: Get.find<AuthController>().isParent(),
              childId: widget.childId,
            );
          },
          errorMessage: 'error',
        );
      }
      // Loading state or initial state
      return Column(
        children: List.generate(5, (index) => index)
            .map(
              (e) => _buildChapterDetailsShimmerContainer(),
            )
            .toList(),
      );
    });
  }
}
