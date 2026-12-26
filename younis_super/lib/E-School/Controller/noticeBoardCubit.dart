import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/announcement.dart';
import 'package:fuodz/E-School/data/repositories/announcementRepository.dart';
import 'package:get/get.dart';

abstract class NoticeBoardState {}

class NoticeBoardInitial extends NoticeBoardState {}

class NoticeBoardFetchInProgress extends NoticeBoardState {}

class NoticeBoardFetchSuccess extends NoticeBoardState {
  final List<Announcement> announcements;
  final int totalPage;
  final int currentPage;
  final bool moreAnnouncementsFetchError;
  final bool fetchMoreAnnouncementsInProgress;

  NoticeBoardFetchSuccess({
    required this.announcements,
    required this.fetchMoreAnnouncementsInProgress,
    required this.moreAnnouncementsFetchError,
    required this.currentPage,
    required this.totalPage,
  });

  NoticeBoardFetchSuccess copyWith({
    List<Announcement>? newAnnouncements,
    bool? newFetchMoreAnnouncementsInProgress,
    bool? newMoreAnnouncementsFetchError,
    int? newCurrentPage,
    int? newTotalPage,
  }) {
    return NoticeBoardFetchSuccess(
      announcements: newAnnouncements ?? announcements,
      fetchMoreAnnouncementsInProgress: newFetchMoreAnnouncementsInProgress ??
          fetchMoreAnnouncementsInProgress,
      moreAnnouncementsFetchError:
          newMoreAnnouncementsFetchError ?? moreAnnouncementsFetchError,
      currentPage: newCurrentPage ?? currentPage,
      totalPage: newTotalPage ?? totalPage,
    );
  }
}

class NoticeBoardFetchFailure extends NoticeBoardState {
  final String errorMessage;

  NoticeBoardFetchFailure({required this.errorMessage});
}

class NoticeBoardController extends GetxController {
  final AnnouncementRepository _announcementRepository;

  // Using an observable for state management
  final state = Rx<NoticeBoardState>(NoticeBoardInitial());

  NoticeBoardController(this._announcementRepository);

  List<Announcement> get announcements =>
      state.value is NoticeBoardFetchSuccess
          ? (state.value as NoticeBoardFetchSuccess).announcements
          : [];

  Future<void> fetchNoticeBoardDetails({required bool useParentApi}) async {
    try {
      state.value = NoticeBoardFetchInProgress();
      final result = await _announcementRepository.fetchAnnouncements(
        isGeneralAnnouncement: true,
        childId: 0,
        useParentApi: useParentApi,
      );
      state.value = NoticeBoardFetchSuccess(
        announcements: Safe.listOf<Announcement>(result['announcements']),
        fetchMoreAnnouncementsInProgress: false,
        moreAnnouncementsFetchError: false,
        currentPage: result['currentPage'],
        totalPage: result['totalPage'],
      );
    } catch (e) {
      state.value = NoticeBoardFetchFailure(errorMessage: e.toString());
    }
  }

  bool hasMore() {
    if (state.value is NoticeBoardFetchSuccess) {
      return (state.value as NoticeBoardFetchSuccess).currentPage <
          (state.value as NoticeBoardFetchSuccess).totalPage;
    }
    return false;
  }

  Future<void> fetchMoreAnnouncements({required bool useParentApi}) async {
    if (state.value is NoticeBoardFetchSuccess) {
      if ((state.value as NoticeBoardFetchSuccess).fetchMoreAnnouncementsInProgress) {
        return;
      }
      try {
        state.value = (state.value as NoticeBoardFetchSuccess)
            .copyWith(newFetchMoreAnnouncementsInProgress: true);

        // Fetch more announcements
        final moreAssignmentsResult = await _announcementRepository.fetchAnnouncements(
          isGeneralAnnouncement: true,
          childId: 0,
          useParentApi: useParentApi,
          page: (state.value as NoticeBoardFetchSuccess).currentPage + 1,
        );

        final currentState = state.value as NoticeBoardFetchSuccess;
        List<Announcement> announcements = currentState.announcements;

        // Add more announcements into original announcements list
        announcements.addAll(Safe.listOf<Announcement>(moreAssignmentsResult['announcements']));

        state.value = NoticeBoardFetchSuccess(
          fetchMoreAnnouncementsInProgress: false,
          announcements: announcements,
          moreAnnouncementsFetchError: false,
          currentPage: moreAssignmentsResult['currentPage'],
          totalPage: moreAssignmentsResult['totalPage'],
        );
      } catch (e) {
        state.value = (state.value as NoticeBoardFetchSuccess).copyWith(
          newFetchMoreAnnouncementsInProgress: false,
          newMoreAnnouncementsFetchError: true,
        );
      }
    }
  }
}
