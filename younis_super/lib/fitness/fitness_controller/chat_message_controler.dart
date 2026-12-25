import 'package:get/get.dart';
import '../models/question_answer_model.dart';

class ChatMessageController extends GetxController {
  var answer = ''.obs; // Observable for answer text
  var isLoading = false.obs; // Observable for loading state

  // Method to set the answer and loading state
  void updateAnswer(String newAnswer) {
    answer.value = newAnswer;
    isLoading.value = false; // Set loading to false when answer is updated
  }

  // Method to start loading state
  void setLoading() {
    isLoading.value = true;
  }
}
