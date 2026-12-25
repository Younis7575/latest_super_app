import 'package:equatable/equatable.dart';
import 'package:fuodz/E-School/data/repositories/assignmentRepository.dart';
import 'package:get/get.dart';

abstract class UndoAssignmentSubmissionState extends Equatable {}

class UndoAssignmentSubmissionInitial extends UndoAssignmentSubmissionState {
  @override
  List<Object?> get props => [];
}

class UndoAssignmentSubmissionInProgress extends UndoAssignmentSubmissionState {
  @override
  List<Object?> get props => [];
}

class UndoAssignmentSubmissionSuccess extends UndoAssignmentSubmissionState {
  @override
  List<Object?> get props => [];
}

class UndoAssignmentSubmissionFailure extends UndoAssignmentSubmissionState {
  final String errorMessage;

  UndoAssignmentSubmissionFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

class UndoAssignmentSubmissionController extends GetxController {
  final AssignmentRepository _assignmentRepository;

  // Using an observable for state management
  final state = Rx<UndoAssignmentSubmissionState>(UndoAssignmentSubmissionInitial());

  UndoAssignmentSubmissionController(this._assignmentRepository);

  Future<void> undoAssignmentSubmission({required int assignmentSubmissionId}) async {
    try {
      state.value = UndoAssignmentSubmissionInProgress();
      await _assignmentRepository.deleteAssignment(
        assignmentSubmissionId: assignmentSubmissionId,
      );
      state.value = UndoAssignmentSubmissionSuccess();
    } catch (e) {
      state.value = UndoAssignmentSubmissionFailure(e.toString());
    }
  }
}
