import 'package:fuodz/E-School/data/models/exam.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:get/get.dart';

class ExamDetailsState {
  // Base class for states
}

class ExamDetailsInitial extends ExamDetailsState {}

class ExamDetailsFetchSuccess extends ExamDetailsState {
  final List<Exam> examList;

  ExamDetailsFetchSuccess({required this.examList});
}

class ExamDetailsFetchFailure extends ExamDetailsState {
  final String errorMessage;

  ExamDetailsFetchFailure(this.errorMessage);
}

class ExamDetailsFetchInProgress extends ExamDetailsState {}

class ExamDetailsController extends GetxController {
  final StudentRepository _studentRepository;

  final state = Rx<ExamDetailsState>(ExamDetailsInitial());

  ExamDetailsController(this._studentRepository);

  void fetchStudentExamsList({
    required bool useParentApi,
    required int examStatus,
    int? childId,
  }) {
    state.value = ExamDetailsFetchInProgress();
    _studentRepository
        .fetchExamsList(
          childId: childId ?? 0,
          examStatus: examStatus,
          useParentApi: useParentApi,
        )
        .then((value) {
          state.value = ExamDetailsFetchSuccess(examList: value);
        })
        .catchError((e) {
          state.value = ExamDetailsFetchFailure(e.toString());
        });
  }
}
