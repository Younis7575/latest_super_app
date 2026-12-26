import 'package:fuodz/utils/safe.dart';
class Answers {
  Answers(
    {required this.id, required this.optionId, required this.answer,});
  late final int id;
  late final int optionId;
  late final String answer;
  
  Answers.fromJson(Map<String, dynamic> json) {
    id = Safe.integer(json['id']);
    optionId = Safe.integer(json['option_id']);
    answer = Safe.str(json['answer']);
  }
}
