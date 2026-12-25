import 'package:get/get.dart';
import 'package:fuodz/E-School/data/models/teacher.dart';
import 'package:fuodz/E-School/data/repositories/parentRepository.dart';

class ChildTeachersState {
  // Base class for states
}

class ChildTeachersInitial extends ChildTeachersState {}

class ChildTeachersFetchInProgress extends ChildTeachersState {}

class ChildTeachersFetchSuccess extends ChildTeachersState {
  final List<Teacher> teachers;

  ChildTeachersFetchSuccess({required this.teachers});
}

class ChildTeachersFetchFailure extends ChildTeachersState {
  final String errorMessage;

  ChildTeachersFetchFailure(this.errorMessage);
}

class ChildTeachersController extends GetxController {
  final ParentRepository _parentRepository;

  final state = Rx<ChildTeachersState>(ChildTeachersInitial());

  ChildTeachersController(this._parentRepository, int childId);

  get isLoading => null;

  get teachers => null;

  Future<void> fetchChildTeachers({required int childId}) async {
    state.value = ChildTeachersFetchInProgress();
    try {
      final teachers = await _parentRepository.fetchChildTeachers(childId: childId);
      state.value = ChildTeachersFetchSuccess(teachers: teachers);
    } catch (e) {
      state.value = ChildTeachersFetchFailure(e.toString());
    }
  }
}
