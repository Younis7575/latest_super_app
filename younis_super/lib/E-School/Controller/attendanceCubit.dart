import 'package:fuodz/utils/safe.dart';
import 'package:get/get.dart';
import 'package:fuodz/E-School/data/models/sessionYear.dart';
import 'package:fuodz/E-School/data/models/attendanceDay.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';

class AttendanceController extends GetxController {
  final StudentRepository _studentRepository;

  var attendanceDays = <AttendanceDay>[].obs;
  var sessionYear = SessionYear.empty().obs;

  var isLoading = true.obs;
  var errorMessage = ''.obs;

  AttendanceController(this._studentRepository);

  // type: 1 = present, 0 = absent
  List<AttendanceDay> get presentDays =>
      attendanceDays.where((day) => day.type == 1).toList();

  List<AttendanceDay> get absentDays =>
      attendanceDays.where((day) => day.type == 0).toList();

  // Fetch attendance data
  Future<void> fetchAttendance({
    required int month,
    required int year,
    required bool useParentApi,
    int? childId,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _studentRepository.fetchAttendance(
        month: month,
        year: year,
        childId: childId ?? 0,
        useParentApi: useParentApi,
      );

      // Use fromJson to correctly parse sessionYear
      sessionYear.value = result['sessionYear'];
      attendanceDays.assignAll(Safe.listOf<AttendanceDay>(result['attendanceDays']));
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
