import 'package:fuodz/fundraising/backend/utils/api_method.dart';
import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class ApiService {
  Map<String, String> header = {};

  void callPost({
    required Function(Object response) completion,
    required String url,
    Map<String, dynamic>? param,
  }) {
    Map<String, String> params = {};
    param?.forEach((key, value) {
      params[key] = "$value";
    });

    ownServerAuth(url)
        .then((auth) => http.post(Uri.parse(url),
            headers: {...header, ...auth}, body: params))
        .then(
      (value) {
        var response = jsonDecode(value.body);
        completion.call(response);
      },
    );
  }

  void callGet(
      {required String url, required Function(Object response) completion}) {
    http.get(Uri.parse(url), headers: header).then((value) {
      log(url);
      var response = jsonDecode(value.body);
log(response.data);
      completion(response);
    });
  }
}
