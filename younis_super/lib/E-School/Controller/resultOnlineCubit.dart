import 'package:fuodz/E-School/data/models/resultOnlineDetails.dart';
import 'package:fuodz/E-School/data/repositories/resultRepository.dart';
import 'package:get/get.dart';

abstract class ResultOnlineState {}

class ResultOnlineInitial extends ResultOnlineState {}

class ResultOnlineFetchInProgress extends ResultOnlineState {}

class ResultOnlineFetchSuccess extends ResultOnlineState {
  final ResultOnlineDetails result;

  ResultOnlineFetchSuccess({required this.result});
}

class ResultOnlineFetchFailure extends ResultOnlineState {
  final String errorMessage;

  ResultOnlineFetchFailure({required this.errorMessage});
}

class ResultOnlineController extends GetxController {
  final ResultOnlineRepository resultOnlineRepository;

  // Using an observable for state management
  final state = Rx<ResultOnlineState>(ResultOnlineInitial());

  ResultOnlineController(this.resultOnlineRepository);


  Future<void> fetchResultOnlineDetails({
    required bool useParentApi,
    required int childId,
    required int examId,
  }) async {
    try {
      state.value = ResultOnlineFetchInProgress();
      final result = await resultOnlineRepository.getOnlineResultDetails(
        examId: examId,
        childId: childId,
        useParentApi: useParentApi,
      );
      state.value =
          ResultOnlineFetchSuccess(result: result);
    } catch (e) {
      state.value = ResultOnlineFetchFailure(errorMessage: e.toString())
         ;
    }
  }

  List<QuestionData> getCorrectAnswersByMark(int questionMark) {
    if (state.value is ResultOnlineFetchSuccess) {
      return (state.value as ResultOnlineFetchSuccess)
          .result
          .correctAnswers!
          .questionData!
          .where((element) => element.marks == questionMark)
          .toList();
    }
    return [];
  }

  List<int?> getUniqueCorrectAnswerMark() {
    if (state.value is ResultOnlineFetchSuccess) {
      final correctAnswers = (state.value as ResultOnlineFetchSuccess)
          .result
          .correctAnswers!
          .questionData!
          .map((e) => e.marks)
          .toSet()
          .toList();
      final incorrectAnswers = (state.value as ResultOnlineFetchSuccess)
          .result
          .inCorrectAnswers!
          .questionData!
          .map((e) => e.marks)
          .toSet()
          .toList();
      var uniqueMarks1 = (correctAnswers + incorrectAnswers).toSet().toList();
      uniqueMarks1.sort();
      final uniqueMarks = uniqueMarks1.reversed.toList(); //descending order

      return uniqueMarks;
    }
    return [];
  }

  int getTotalQuestionsOfMark(int marks) {
    if (state.value is ResultOnlineFetchSuccess) {
      final total = ((state.value as ResultOnlineFetchSuccess)
              .result
              .correctAnswers!
              .questionData!
              .where((element) => element.marks == marks)
              .toList()
              .length) +
          ((state.value as ResultOnlineFetchSuccess)
              .result
              .inCorrectAnswers!
              .questionData!
              .where((element) => element.marks == marks)
              .toList()
              .length);
      return total;
    }
    return 0;
  }

  List<QuestionData> getIncorrectAnswersByMark(int questionMark) {
    if (state.value is ResultOnlineFetchSuccess) {
      return (state.value as ResultOnlineFetchSuccess)
          .result
          .inCorrectAnswers!
          .questionData!
          .where((element) => element.marks == questionMark)
          .toList();
    }
    return [];
  }
}
