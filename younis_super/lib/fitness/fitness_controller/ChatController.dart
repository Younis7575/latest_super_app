// import 'dart:async';
// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:fuodz/fitness/store/UserStore/UserStore.dart';
// import 'package:get/get.dart';
// import 'package:chat_gpt_flutter/chat_gpt_flutter.dart';
// import '../models/question_answer_model.dart';


// class ChattingController extends GetxController {
//   // Find the instance of UserStore using GetX dependency injection
//   final UserStore userStore = Get.put(UserStore());

//   // Initialize ChatGpt with the API key from UserStore
//   late ChatGpt chatGpt = ChatGpt(apiKey: userStore.chatGptApiKey.value); // Using .value to access the actual string

//   RxList<QuestionAnswerModel> questionAnswers = <QuestionAnswerModel>[].obs;
//   RxBool isLoading = false.obs;

//   TextEditingController msgController = TextEditingController();
//   ScrollController scrollController = ScrollController();
//   StreamSubscription<StreamCompletionResponse>? streamSubscription;

//   String selectedText = '';
//   String question = '';

//   void sendMessage() async {
//     if (selectedText.isNotEmpty) {
//       question = selectedText + msgController.text;
//     } else {
//       question = msgController.text;
//     }

//     msgController.clear();
//     questionAnswers.insert(0, QuestionAnswerModel(
//       question: question,
//       answer: StringBuffer(),
//       isLoading: true,
//       smartCompose: selectedText,
//     ));

//     final testRequest = ChatCompletionRequest(
//       stream: true,
//       maxTokens: 4000,
//       messages: [Message(role: Role.user.name, content: question)],
//       model: ChatGptModel.gpt35Turbo,
//     );

//     await _streamResponse(testRequest);
//     questionAnswers[0].isLoading = false;
//   }

//   Future<dynamic> _streamResponse(ChatCompletionRequest request) async {
//     streamSubscription?.cancel();

//     try {
//       final stream = await chatGpt.createChatCompletionStream(request);

//       streamSubscription = stream?.listen((event) {
//         if (event.streamMessageEnd) {
//           streamSubscription?.cancel();
//         } else {
//           questionAnswers.first.answer!.write(event.choices?.first.delta?.content);
//         }
//       });
//     } catch (error) {
//       questionAnswers.first.answer!.write("Too many requests, please try again");
//       print("Error occurred: $error");
//     }
//   }

//   void clearChat() {
//     questionAnswers.clear();
//   }

//   @override
//   void dispose() {
//     msgController.dispose();
//     streamSubscription?.cancel();
//     super.dispose();
//   }
// }