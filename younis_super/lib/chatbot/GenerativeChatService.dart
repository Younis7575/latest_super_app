import 'dart:convert';

import 'package:fuodz/constants/api.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

/// Talks to the AI through our own server, which holds the key.
class GenerativeChatService extends GetxService {
  final List<Map<String, String>> _history = [];

  // Method to send a message and get a response from the model
  Future<String> sendMessage(String message) async {
    const url = '${Api.host}/api/chatbot';
    final asked = {'role': 'user', 'text': message};
    var context = [..._history, asked];
    // The latest part of the talk, beginning with something the user said.
    if (context.length > 19) context = context.sublist(context.length - 19);
    try {
      final response = await http
          .post(Uri.parse(url),
              headers: {...await ownServerAuth(url), 'Content-Type': 'application/json'},
              body: jsonEncode({'messages': context}))
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 401) return 'Please login first.';
      final data = jsonDecode(response.body);
      if (response.statusCode != 200) return data['message'] ?? 'Please try again later.';
      _history.addAll([asked, {'role': 'model', 'text': data['text']}]);
      return data['text'];
    } catch (e) {
      print('Chatbot: $e');
      return 'Could not reach the server.';
    }
  }
}

void setupGenerativeChatService() { 
  Get.put(GenerativeChatService());
}
