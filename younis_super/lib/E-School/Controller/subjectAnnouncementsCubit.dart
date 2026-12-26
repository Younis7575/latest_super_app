import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/announcement.dart';
import 'package:fuodz/E-School/data/models/subject.dart';
import 'package:fuodz/E-School/data/repositories/announcementRepository.dart';
import 'package:get/get.dart';

class SubjectAnnouncementState {
  const SubjectAnnouncementState();
}

class SubjectAnnouncementInitial extends SubjectAnnouncementState {}

class SubjectAnnouncementFetchInProgress extends SubjectAnnouncementState {}

class SubjectAnnouncementFetchSuccess extends SubjectAnnouncementState {
  final List<Announcement> announcements;
  final int totalPage;
  final int currentPage;
  final bool moreAnnouncementsFetchError;
  final bool fetchMoreAnnouncementsInProgress;

  SubjectAnnouncementFetchSuccess({
    required this.announcements,
    required this.fetchMoreAnnouncementsInProgress,
    required this.moreAnnouncementsFetchError,
    required this.currentPage,
    required this.totalPage,
  });

  SubjectAnnouncementFetchSuccess copyWith({
    List<Announcement>? newAnnouncements,
    bool? newFetchMoreAnnouncementsInProgress,
    bool? newMoreAnnouncementsFetchError,
    int? newCurrentPage,
    int? newTotalPage,
  }) {
    return SubjectAnnouncementFetchSuccess(
      announcements: newAnnouncements ?? announcements,
      fetchMoreAnnouncementsInProgress: newFetchMoreAnnouncementsInProgress ?? fetchMoreAnnouncementsInProgress,
      moreAnnouncementsFetchError: newMoreAnnouncementsFetchError ?? moreAnnouncementsFetchError,
      currentPage: newCurrentPage ?? currentPage,
      totalPage: newTotalPage ?? totalPage,
    );
  }
}

class SubjectAnnouncementFetchFailure extends SubjectAnnouncementState {
  final String errorMessage;

  SubjectAnnouncementFetchFailure({required this.errorMessage});
}

class SubjectAnnouncementController extends GetxController {
  final AnnouncementRepository _announcementRepository;

  final state = Rx<SubjectAnnouncementState>(SubjectAnnouncementInitial());

  SubjectAnnouncementController(this._announcementRepository);

  Future<void> fetchSubjectAnnouncement({
    required bool useParentApi,
    int? childId,
    required int subjectId,
  }) async {
    state.value = SubjectAnnouncementFetchInProgress();

    try {
      final result = await _announcementRepository.fetchAnnouncements(
        isGeneralAnnouncement: false,
        childId: childId ?? 0,
        subjectId: subjectId,
        useParentApi: useParentApi,
      );
      state.value = SubjectAnnouncementFetchSuccess(
        announcements: Safe.listOf<Announcement>(result['announcements']),
        fetchMoreAnnouncementsInProgress: false,
        moreAnnouncementsFetchError: false,
        currentPage: result['currentPage'],
        totalPage: result['totalPage'],
      );
    } catch (e) {
      state.value = SubjectAnnouncementFetchFailure(errorMessage: e.toString());
    }
  }

  bool hasMore() {
    if (state.value is SubjectAnnouncementFetchSuccess) {
      return (state.value as SubjectAnnouncementFetchSuccess).currentPage <
          (state.value as SubjectAnnouncementFetchSuccess).totalPage;
    }
    return false;
  }

  Future<void> fetchMoreAnnouncements({
    required bool useParentApi,
    int? childId,
    required int subjectId,
  }) async {
    if (state.value is SubjectAnnouncementFetchSuccess) {
      if ((state.value as SubjectAnnouncementFetchSuccess).fetchMoreAnnouncementsInProgress) {
        return;
      }
      try {
        final currentState = state.value as SubjectAnnouncementFetchSuccess;
        state.value = currentState.copyWith(newFetchMoreAnnouncementsInProgress: true);

        // Fetch more announcements
        final moreAssignmentsResult = await _announcementRepository.fetchAnnouncements(
          subjectId: subjectId,
          isGeneralAnnouncement: false,
          childId: childId ?? 0,
          useParentApi: useParentApi,
          page: currentState.currentPage + 1,
        );

        List<Announcement> announcements = List.from(currentState.announcements);
        announcements.addAll(Safe.listOf<Announcement>(moreAssignmentsResult['announcements']));

        state.value = SubjectAnnouncementFetchSuccess(
          fetchMoreAnnouncementsInProgress: false,
          announcements: announcements,
          moreAnnouncementsFetchError: false,
          currentPage: moreAssignmentsResult['currentPage'],
          totalPage: moreAssignmentsResult['totalPage'],
        );
      } catch (e) {
        if (state.value is SubjectAnnouncementFetchSuccess) {
          state.value = (state.value as SubjectAnnouncementFetchSuccess).copyWith(
            newFetchMoreAnnouncementsInProgress: false,
            newMoreAnnouncementsFetchError: true,
          );
        }
      }
    }
  }

}
