import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:fuodz/E-School/data/models/assignment.dart';
import 'package:fuodz/E-School/data/repositories/assignmentRepository.dart';
import 'package:get/get.dart';

abstract class UploadAssignmentState extends Equatable {}

class UploadAssignmentInitial extends UploadAssignmentState {
  @override
  List<Object?> get props => [];
}

class UploadAssignmentInProgress extends UploadAssignmentState {
  final double uploadedProgress;

  UploadAssignmentInProgress(this.uploadedProgress);
  @override
  List<Object?> get props => [uploadedProgress];
}

class UploadAssignmentFetchSuccess extends UploadAssignmentState {
  final AssignmentSubmission assignmentSubmission;

  UploadAssignmentFetchSuccess({required this.assignmentSubmission});
  @override
  List<Object?> get props => [assignmentSubmission];
}

class UploadAssignmentCanceled extends UploadAssignmentState {
  @override
  List<Object?> get props => [];
}

class UploadAssignmentFailure extends UploadAssignmentState {
  final String errorMessage;

  UploadAssignmentFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

class UploadAssignmentController extends GetxController {
  final AssignmentRepository _assignmentRepository;

  UploadAssignmentController(this._assignmentRepository);

  // Using an observable for state management
  final state = Rx<UploadAssignmentState>(UploadAssignmentInitial());
  CancelToken _cancelToken = CancelToken();


  void _uploadAssignmentPercentage(double percentage) {
    state.value = UploadAssignmentInProgress(percentage);
  }

  Future<void> uploadAssignment({
    required int assignmentId,
    required List<String> filePaths,
  }) async {
    _cancelToken = CancelToken();
    state.value = UploadAssignmentInProgress(0.0);
    try {
      final result = await _assignmentRepository.submitAssignment(
        assignmentId: assignmentId,
        filePaths: filePaths,
        cancelToken: _cancelToken,
        updateUploadAssignmentPercentage: _uploadAssignmentPercentage,
      );

      state.value = UploadAssignmentFetchSuccess(assignmentSubmission: result);
    } catch (e) {
      if (_cancelToken.isCancelled) {
        state.value = UploadAssignmentCanceled();
      } else {
        state.value = UploadAssignmentFailure(e.toString());
      }
    }
  }

  void cancelUploadAssignmentProcess() {
    _cancelToken.cancel();
  }
}
