import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:get/get.dart';

class ReportTabSelectionController extends GetxController {
  // Reactive property to hold the selected tab title
  var reportFilterTabTitle = assignmentKey.obs; // Default to assignmentKey

  void changeReportFilterTabTitle(String newTitle) {
    reportFilterTabTitle.value = newTitle; // Update the reactive property
  }

  bool isReportAssignment() {
    return reportFilterTabTitle.value == assignmentKey; // Check if the current tab is assignment
  }
}
