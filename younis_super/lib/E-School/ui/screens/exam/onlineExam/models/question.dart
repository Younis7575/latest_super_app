import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/ui/screens/exam/onlineExam/models/answerOption.dart';
import 'package:fuodz/E-School/ui/screens/exam/onlineExam/models/answers.dart';
import 'package:flutter/foundation.dart';

class Question {
  final String? question;
  final int? id;
  final String? imageUrl;
  final List<Answers>? correctAnswer;
  final String? note;
  final List<int>? submittedAnswerId;
  final int? questionType;
  final List<AnswerOption>? answerOptions;
  final bool attempted;
  final String? marks;

  Question({
    this.questionType,
    this.answerOptions,
    this.correctAnswer,
    this.id,
    this.note,
    this.question,
    this.imageUrl,
    this.attempted = false,
    this.submittedAnswerId,
    this.marks,
  });

  static Question fromJson(Map questionJson) {
    if (kDebugMode) {
      print(questionJson.values.toSet());
    }
    List<AnswerOption> options = (Safe.list(questionJson['options']))
        .map((e) => AnswerOption.fromJson(Map.from(Safe.map(e))))
        .toList();
    if (kDebugMode) {
      print("options ${options.toList()}");
    }
    options.shuffle();

    List<Answers>? trueAns = (Safe.list(questionJson['answers']))
        .map((e) => Answers.fromJson(Map.from(Safe.map(e))))
        .toList();
    if (kDebugMode) {
      print("true Answers ${trueAns.toList()}");
    }
    return Question(
      id: questionJson['id'],
      imageUrl: questionJson['image'],
      correctAnswer: trueAns,
      question: questionJson['question'],
      note: questionJson['note'] ?? "",
      questionType: questionJson['question_type'] ?? 0,
      marks: questionJson['marks'].toString(),
      answerOptions: options,
      submittedAnswerId: [0],
    );
  }

  Question updateQuestionWithAnswer({required List<int> submittedAnswerId}) {
    return Question(
      marks: marks,
      submittedAnswerId: submittedAnswerId,
      answerOptions: answerOptions,
      attempted: submittedAnswerId.isNotEmpty,
      correctAnswer: correctAnswer,
      id: id,
      imageUrl: imageUrl,
      note: note,
      question: question,
      questionType: questionType,
    );
  }
}
