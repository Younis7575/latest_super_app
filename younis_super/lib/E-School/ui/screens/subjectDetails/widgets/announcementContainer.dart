import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/subjectAnnouncementsCubit.dart';
import 'package:fuodz/E-School/data/models/announcement.dart';
import 'package:fuodz/E-School/ui/widgets/announcementDetailsContainer.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/ui/widgets/noDataContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoaders/announcementShimmerLoadingContainer.dart';
import 'package:fuodz/E-School/utils/animationConfiguration.dart';

import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

class AnnouncementContainer extends StatefulWidget {
  final int subjectId;
  final int? childId;
  const AnnouncementContainer({Key? key, required this.subjectId, this.childId})
      : super(key: key);

  @override
  State<AnnouncementContainer> createState() => _AnnouncementContainerState();
}

class _AnnouncementContainerState extends State<AnnouncementContainer> {
  Widget _buildAnnouncementDetailsContainer({
    required Announcement subjectAnnouncement,
    required int index,
    required int totalAnnouncements,
    required bool hasMoreAnnouncements,
    required bool hasMoreAnnouncementsInProgress,
    required bool fetchMoreAnnouncementsFailure,
  }) {
    return Column(
      children: [
        Animate(
          effects: listItemAppearanceEffects(itemIndex: index),
          child: AnnouncementDetailsContainer(
            announcement: subjectAnnouncement,
          ),
        ),
        //show announcement loading container after last announcement container
        if (index == (totalAnnouncements - 1) &&
            hasMoreAnnouncements &&
            hasMoreAnnouncementsInProgress)
          const AnnouncementShimmerLoadingContainer(),

        if (index == (totalAnnouncements - 1) &&
            hasMoreAnnouncements &&
            fetchMoreAnnouncementsFailure)
          Center(
            child: CupertinoButton(
              child: Text(UiUtils.getTranslatedLabel(context, retryKey)),
              onPressed: () {
                final subjectAnnouncementController =
                    Get.find<SubjectAnnouncementController>();
                final authController = Get.find<AuthController>();

                subjectAnnouncementController.fetchMoreAnnouncements(
                  useParentApi: authController.isParent(),
                  subjectId: widget.subjectId,
                  childId: widget.childId,
                );
              },
            ),
          ),
      ],
    );
  }

  //
  @override
  Widget build(BuildContext context) {
    final subjectAnnouncementController =
        Get.find<SubjectAnnouncementController>();

    return Obx(() {
      final state = subjectAnnouncementController
          .state.value; // Accessing the current state

      if (state is SubjectAnnouncementFetchSuccess) {
        return state.announcements.isEmpty
            ? const NoDataContainer(titleKey: noAnnouncementKey)
            : Column(
                children: List.generate(
                  state.announcements.length,
                  (index) => _buildAnnouncementDetailsContainer(
                    subjectAnnouncement: state.announcements[index],
                    index: index,
                    totalAnnouncements: state.announcements.length,
                    hasMoreAnnouncements:
                        subjectAnnouncementController.hasMore(),
                    hasMoreAnnouncementsInProgress:
                        state.fetchMoreAnnouncementsInProgress,
                    fetchMoreAnnouncementsFailure:
                        state.moreAnnouncementsFetchError,
                  ),
                ),
              );
      }

      if (state is SubjectAnnouncementFetchFailure) {
        return ErrorContainer(
          errorMessageCode: state.errorMessage,
          onTapRetry: () {
            subjectAnnouncementController.fetchSubjectAnnouncement(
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
        children: List.generate(
          UiUtils.defaultShimmerLoadingContentCount,
          (index) => const AnnouncementShimmerLoadingContainer(),
        ),
      );
    });
  }
}
