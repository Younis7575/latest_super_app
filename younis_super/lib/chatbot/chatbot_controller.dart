import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/chatbot/GenerativeChatService.dart';
import 'package:get/get.dart';

class ChatBotChatController extends GetxController {
  final GenerativeChatService generativeChatService = Get.find<GenerativeChatService>();

  RxList<String> chatMessages = <String>[].obs;

  Future<void> sendMessage(String message) async {
    chatMessages.add("You: $message");
    String response = await generativeChatService.sendMessage(message);
    chatMessages.add("AI: $response");
  }
}



