import 'package:fuodz/E-School/data/models/examsOnline.dart';
import 'package:fuodz/E-School/data/repositories/examRepository.dart';
import 'package:fuodz/E-School/ui/screens/exam/onlineExam/models/question.dart';
import 'package:get/get.dart';

class ExamOnlineController extends GetxController {
  final ExamOnlineRepository _examRepository;

  // Define observable state variables
  var questions = <Question>[].obs;
  var totalMarks = 0.obs;
  var totalQues = 0.obs;
  var isLoading = false.obs;

  ExamOnlineController(this._examRepository);

  /// Time the server still gives for the running exam.
  int secondsLeft = 0;

  /// The server compares the key. Gives the reason when the exam cannot start.
  Future<String?> startExam({
    required ExamsOnline exam,
    required int examKey,
  }) async {
    isLoading.value = true;
    try {
      final onlineExamDetailed = await _examRepository.getOnlineExamDetails(
        examId: exam.id,
        examKey: examKey,
      );

      secondsLeft = onlineExamDetailed['secondsLeft'] ?? exam.duration * 60;
      totalQues.value = onlineExamDetailed['totalQuestions'];
      totalMarks.value = onlineExamDetailed['totalMarks'];
      questions.value = arrangeQuestions(onlineExamDetailed['question']);
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  List<Question> arrangeQuestions(List<Question> questions) {
    List<Question> arrangedQuestions = [];
    List<String> marks = questions.map((question) => question.marks!).toSet().toList();

    // Sort marks
    marks.sort((first, second) => int.parse(first).compareTo(int.parse(second)));

    // Arrange questions from low to high mark
    marks.forEach((questionMark) {
      arrangedQuestions.addAll(
        questions.where((element) => element.marks == questionMark).toList(),
      );
    });

    return arrangedQuestions;
  }

  int getQuestionIndexById(int questionId) {
    return questions.indexWhere((element) => element.id == questionId);
  }

  void updateQuestionWithAnswer(int questionId, List<int> submittedAnswerId) {
    final int questionIndex = getQuestionIndexById(questionId);
    if (questionIndex != -1) {
      questions[questionIndex] = questions[questionIndex].updateQuestionWithAnswer(submittedAnswerId: submittedAnswerId);
    }
  }

  /// Gives the reason when the answers were not taken.
  Future<String?> setExamOnlineAnswers({
    required int examId,
    required Map<int, List<int>> selectedAnswersWithQuestionId,
  }) async {
    isLoading.value = true;
    try {
      await _examRepository.setExamOnlineAnswers(
        examId: examId,
        answerData: selectedAnswersWithQuestionId,
      );
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  List<Question> getQuestions() {
    return questions;
  }

  List<Question> getQuestionsByMark(String questionMark) {
    return questions.where((question) => question.marks == questionMark).toList();
  }

  List<String> getUniqueQuestionMark() {
    return questions.map((question) => question.marks!).toSet().toList();
  }

  int getTotalMarks() => totalMarks.value;

  int getTotalQuestions() => totalQues.value;
}
