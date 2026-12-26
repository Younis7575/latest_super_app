import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/examsOnline.dart';
import 'package:fuodz/E-School/data/repositories/examRepository.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class ExamsOnlineState {
  // Base class for states
}

class ExamsOnlineInitial extends ExamsOnlineState {}

class ExamsOnlineFetchInProgress extends ExamsOnlineState {}

class ExamsOnlineFetchSuccess extends ExamsOnlineState {
  final List<ExamsOnline> examList;
  final int totalPage;
  final int currentPage;
  final bool moreExamsFetchError;
  final int? subjectId;
  final bool fetchMoreExamsInProgress;

  ExamsOnlineFetchSuccess({
    required this.examList,
    this.subjectId,
    required this.fetchMoreExamsInProgress,
    required this.moreExamsFetchError,
    required this.currentPage,
    required this.totalPage,
  });

  ExamsOnlineFetchSuccess copyWith({
    List<ExamsOnline>? newExamList,
    bool? newFetchMoreExamsInProgress,
    bool? newMoreExamsFetchError,
    int? newCurrentPage,
    int? newTotalPage,
  }) {
    return ExamsOnlineFetchSuccess(
      subjectId: subjectId,
      examList: newExamList ?? examList,
      fetchMoreExamsInProgress: newFetchMoreExamsInProgress ?? fetchMoreExamsInProgress,
      moreExamsFetchError: newMoreExamsFetchError ?? moreExamsFetchError,
      currentPage: newCurrentPage ?? currentPage,
      totalPage: newTotalPage ?? totalPage,
    );
  }
}

class ExamsOnlineFetchFailure extends ExamsOnlineState {
  final String errorMessage;
  final int? page;
  final int? subjectId;

  ExamsOnlineFetchFailure(this.errorMessage, this.page, this.subjectId);
}

class ExamsOnlineController extends GetxController {
  final ExamOnlineRepository examRepository;
  
  final state = Rx<ExamsOnlineState>(ExamsOnlineInitial());

  ExamsOnlineController(this.examRepository);


  Future<void> getExamsOnline({
    int? page,
    required int subjectId,
    required int childId,
    required bool useParentApi,
  }) async {
    state.value = ExamsOnlineFetchInProgress();
    try {
      final value = await examRepository.getExamsOnline(
        subjectId: subjectId,
        page: page,
        childId: childId,
        useParentApi: useParentApi,
      );

      state.value = ExamsOnlineFetchSuccess(
        subjectId: subjectId,
        examList: Safe.listOf<ExamsOnline>(value['examList']),
        currentPage: value['currentPage'],
        totalPage: value['totalPage'],
        fetchMoreExamsInProgress: false,
        moreExamsFetchError: false,
      );
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      state.value = ExamsOnlineFetchFailure(e.toString(), page, subjectId);
    }
  }

  Future<void> getMoreExamsOnline({
    required int childId,
    required bool useParentApi,
  }) async {
    if (state.value is ExamsOnlineFetchSuccess) {
      final currentState = state.value as ExamsOnlineFetchSuccess;
      if (currentState.fetchMoreExamsInProgress) {
        return; // Prevent multiple requests
      }
      try {
        state.value = currentState.copyWith(newFetchMoreExamsInProgress: true);

        final moreExamsResult = await examRepository.getExamsOnline(
          page: currentState.currentPage + 1,
          subjectId: currentState.subjectId!,
          childId: childId,
          useParentApi: useParentApi,
        );

        List<ExamsOnline> exams = List.from(currentState.examList);
        exams.addAll(Safe.listOf<ExamsOnline>(moreExamsResult['examList']));

        state.value = ExamsOnlineFetchSuccess(
          fetchMoreExamsInProgress: false,
          subjectId: currentState.subjectId,
          examList: exams,
          moreExamsFetchError: false,
          currentPage: moreExamsResult['currentPage'],
          totalPage: moreExamsResult['totalPage'],
        );
      } catch (e) {
        state.value = currentState.copyWith(
          newFetchMoreExamsInProgress: false,
          newMoreExamsFetchError: true,
        );
      }
    }
  }

  bool hasMore() {
    if (state.value is ExamsOnlineFetchSuccess) {
      final currentState = state.value as ExamsOnlineFetchSuccess;
      return currentState.currentPage < currentState.totalPage;
    }
    return false;
  }
}
