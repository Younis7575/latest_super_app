import 'package:equatable/equatable.dart';
import 'package:fuodz/E-School/data/models/timeTableSlot.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:get/get.dart';

abstract class TimeTableState extends Equatable {}

class TimeTableInitial extends TimeTableState {
  @override
  List<Object?> get props => [];
  List<TimeTableSlot> get timeTable => [];

  // List<TimeTableSlot> get timeTable => fa;
}

class TimeTableFetchInProgress extends TimeTableState {
  @override
  List<Object?> get props => [];
}

class TimeTableFetchSuccess extends TimeTableState {
  final List<TimeTableSlot> timeTable;

  TimeTableFetchSuccess({required this.timeTable});
  @override
  List<Object?> get props => [timeTable];
}

class TimeTableFetchFailure extends TimeTableState {
  final String errorMessage;

  TimeTableFetchFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

class TimeTableController extends GetxController {
  final StudentRepository _studentRepository;

  final state = Rx<TimeTableState>(TimeTableInitial());

  TimeTableController(this._studentRepository);

  Future<void> fetchStudentTimeTable(int childId, {required bool useParentApi,}) async {
    state.value = TimeTableFetchInProgress();
    _studentRepository
        .fetchTimeTable(childId: childId ?? 0, useParentApi: useParentApi)
        .then((value) {
      state.value = TimeTableFetchSuccess(timeTable: value);
    }).catchError((e) {
      state.value = TimeTableFetchFailure(e.toString());
    });
  }
}
