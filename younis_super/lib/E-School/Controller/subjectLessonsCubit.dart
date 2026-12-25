import 'package:equatable/equatable.dart';
import 'package:fuodz/E-School/data/models/lesson.dart';
import 'package:fuodz/E-School/data/repositories/subjectRepository.dart';
import 'package:get/get.dart';

abstract class SubjectLessonsState extends Equatable {}

class SubjectLessonsInitial extends SubjectLessonsState {
  @override
  List<Object?> get props => [];
}

class SubjectLessonsFetchInProgress extends SubjectLessonsState {
  @override
  List<Object?> get props => [];
}

class SubjectLessonsFetchSuccess extends SubjectLessonsState {
  final List<Lesson> lessons;

  SubjectLessonsFetchSuccess({required this.lessons});
  @override
  List<Object?> get props => [lessons];
}

class SubjectLessonsFetchFailure extends SubjectLessonsState {
  final String errorMessage;

  SubjectLessonsFetchFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

class SubjectLessonsController extends GetxController {
  final SubjectRepository _subjectRepository;

  final state = Rx<SubjectLessonsState>(SubjectLessonsInitial());

  SubjectLessonsController(this._subjectRepository);

  void fetchSubjectLessons({
    required int subjectId,
    required bool useParentApi,
    int? childId,
  }) {
    state.value = SubjectLessonsFetchInProgress();
    _subjectRepository
        .getLessons(
          subjectId: subjectId,
          childId: childId ?? 0,
          useParentApi: useParentApi,
        )
        .then((lessons) {
          state.value = SubjectLessonsFetchSuccess(lessons: lessons);
        })
        .catchError((e) {
          state.value = SubjectLessonsFetchFailure(e.toString());
        });
  }
}
