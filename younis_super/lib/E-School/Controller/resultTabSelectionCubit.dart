import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:get/get.dart';

class ResultTabSelectionState {
  // online or offline
  String resultFilterTabTitle;
  int resultFilterBySubjectId;

  ResultTabSelectionState({
    required this.resultFilterBySubjectId,
    required this.resultFilterTabTitle,
  });
}

class ResultTabSelectionController extends GetxController {
  // Initial state
  var state = ResultTabSelectionState(
    resultFilterBySubjectId: 0,
    resultFilterTabTitle: offlineKey,
  ).obs;

  ResultTabSelectionState get currentState => state.value; // offline by default

  void changeResultFilterTabTitle(String resultFilterTabTitle) {
    state.update((val) {
      val!.resultFilterTabTitle = resultFilterTabTitle;
    });
  }

  void changeResultFilterBySubjectId(int resultFilterBySubjectId) {
    state.update((val) {
      val!.resultFilterBySubjectId = resultFilterBySubjectId;
    });
  }

  bool isResultOnline() {
    // Change bool to int if required to use further for API
    return state.value.resultFilterTabTitle == onlineKey;
  }
}
