import 'package:fuodz/fitness/main.dart';
import 'package:get/get.dart';

class ChatBotEmptyController extends GetxController {
  // Observable list of questions
  var questionList = <String>[
     "Que1",
     "Que2",
     "Que3",
  ].obs;

  // Function to handle tap on a question
  void onQuestionTap(String question) {
    // Call the onTap function with the selected question
    // You may also implement any other logic you want to handle here
  }
}
