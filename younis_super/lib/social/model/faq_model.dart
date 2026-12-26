import 'package:fuodz/utils/safe.dart';


class FAQModel {
  int id;
  String question;
  String answer;

  FAQModel({
    required this.id,
    required this.question,
    required this.answer,
    // required this.subCategories,
  });

  factory FAQModel.fromJson(Map<String, dynamic> json) => FAQModel(
    id: Safe.integer(json["id"]),
    question: Safe.str(json["question"]),
    answer: Safe.str(json["answer"]),
  );
}




