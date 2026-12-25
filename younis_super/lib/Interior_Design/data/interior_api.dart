import 'dart:convert';

import 'package:fuodz/constants/api.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

/// What the admin panel holds for this mini app. Until it has loaded, or when the server cannot be reached,
/// the value is null and the screens show their built-in lists.
class InteriorApi {
  static final Rxn<Map<String, dynamic>> data = Rxn<Map<String, dynamic>>();

  static Future<void> load() async {
    try {
      final response = await http
          .get(Uri.parse('${Api.host}/api/interior/home'), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) data.value = jsonDecode(response.body);
    } catch (e) {
      print('Interior design: $e');
    }
  }

  static List<Map<String, dynamic>>? list(String key) =>
      (data.value?[key] as List?)?.cast<Map<String, dynamic>>();
}
