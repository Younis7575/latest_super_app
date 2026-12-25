import 'package:fuodz/constants/api.dart';
import 'package:fuodz/services/auth.service.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../model/common/error_message_model.dart';
import 'custom_snackbar.dart';

/// Login token for our own server, so it knows who is posting. Other servers never get it.
Future<Map<String, String>> ownServerAuth(String url) async {
  final token = await AuthServices.getAuthBearerToken();
  return {
    'Accept': 'application/json',
    if (token.isNotEmpty && url.startsWith('${Api.baseUrl}/'))
      'Authorization': 'Bearer $token',
  };
}

class ApiMethod {
  // Get method
  Future<Map<String, dynamic>?> get(String url) async {
    final response =
        await http.get(Uri.parse(url)).timeout(Duration(seconds: 45));

    return jsonDecode(response.body);
  }

  // Post Method
  Future<Map<String, dynamic>?> post(String url, Map<String, dynamic> body,
      {int code = 200, int duration = 30, bool showResult = false}) async {
    log(url);
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: await ownServerAuth(url),
            body: jsonEncode(body),
          )
          .timeout(Duration(seconds: duration));

      if (showResult) {}
      log(response.body);

      if (response.statusCode == code) {
        return jsonDecode(response.body);
      } else {
        ErrorResponse res = ErrorResponse.fromJson(jsonDecode(response.body));

        CustomSnackBar.error(res.message.error.toString());

        return null;
      }
    } on SocketException {
      CustomSnackBar.error('Check your Internet Connection and try again!');

      return null;
    } on TimeoutException {
      CustomSnackBar.error('Something Went Wrong! Try again');

      return null;
    } on http.ClientException {
      return null;
    } catch (e) {
      return null;
    }
  }

  // Param get method
  Future<Map<String, dynamic>?> paramGet(String url, Map<String, String> body,
      {int code = 200, int duration = 15, bool showResult = false}) async {
    if (showResult) {}

    try {
      final response = await http
          .get(
            Uri.parse(url).replace(queryParameters: body),
          )
          .timeout(const Duration(seconds: 15));

      if (showResult) {}

      if (response.statusCode == code) {
        return jsonDecode(response.body);
      } else {
        ErrorResponse res = ErrorResponse.fromJson(jsonDecode(response.body));

        CustomSnackBar.error(res.message.error.toString());

        return null;
      }
    } on SocketException {
      CustomSnackBar.error('Check your Internet Connection and try again!');

      return null;
    } on TimeoutException {
      CustomSnackBar.error('Something Went Wrong! Try again');

      return null;
    } on http.ClientException {
      return null;
    } catch (e) {
      return null;
    }
  }

  // Post Method
  Future<Map<String, dynamic>?> multipart(
      String url, Map<String, String> body, String filepath, String filedName,
      {int code = 200, bool showResult = false}) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(url),
      )
        ..fields.addAll(body)
        ..headers.addAll({
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          ...await ownServerAuth(url),
        })
        ..files.add(await http.MultipartFile.fromPath(filedName, filepath));
      var response = await request.send();
      var jsonData = await http.Response.fromStream(response);

      if (response.statusCode == code) {
        return jsonDecode(jsonData.body) as Map<String, dynamic>;
      } else {
        ErrorResponse res = ErrorResponse.fromJson(jsonDecode(jsonData.body));

        CustomSnackBar.error(res.message.error.toString());

        // CustomSnackBar.error(
        //     jsonDecode(response.body)['message']['error'].toString());
        return null;
      }
    } on SocketException {
      CustomSnackBar.error('Check your Internet Connection and try again!');

      return null;
    } on TimeoutException {
      CustomSnackBar.error('Something Went Wrong! Try again');

      return null;
    } on http.ClientException {
      return null;
    } catch (e) {
      return null;
    }
  }

  // multipart multi file Method
  Future<Map<String, dynamic>?> multipartMultiFile(
    String url,
    Map<String, String> body, {
    int code = 200,
    bool showResult = false,
    required List<String> pathList,
    required List<String> fieldList,
  }) async {
    try {
      if (showResult) {}

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(url),
      )
        ..fields.addAll(body)
        ..headers.addAll({
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        });

      for (int i = 0; i < fieldList.length; i++) {
        request.files
            .add(await http.MultipartFile.fromPath(fieldList[i], pathList[i]));
      }

      var response = await request.send();
      var jsonData = await http.Response.fromStream(response);

      if (response.statusCode == code) {
        return jsonDecode(jsonData.body) as Map<String, dynamic>;
      } else {
        ErrorResponse res = ErrorResponse.fromJson(jsonDecode(jsonData.body));

        CustomSnackBar.error(res.message.error.toString());

        // CustomSnackBar.error(
        //     jsonDecode(response.body)['message']['error'].toString());
        return null;
      }
    } on SocketException {
      CustomSnackBar.error('Check your Internet Connection and try again!');

      return null;
    } on TimeoutException {
      CustomSnackBar.error('Something Went Wrong! Try again');

      return null;
    } on http.ClientException {
      return null;
    } catch (e) {
      return null;
    }
  }

  // Delete method
  Future<Map<String, dynamic>?> delete(String url,
      {int code = 202,
      bool isLogout = false,
      int duration = 15,
      bool showResult = false}) async {
    try {
      if (isLogout) {
// headers

// ..addAll({"fcm_token": await FirebaseMessaging.instance.getToken()});
      }

      final response = await http
          .delete(
            Uri.parse(url),
          )
          .timeout(Duration(seconds: duration));

      if (showResult) {}

      if (response.statusCode == code) {
// LocalStorage.clear();

        return jsonDecode(response.body);
      } else {
        ErrorResponse res = ErrorResponse.fromJson(jsonDecode(response.body));

        CustomSnackBar.error(res.message.error.toString());

        return null;
      }
    } on SocketException {
      CustomSnackBar.error('Check your Internet Connection and try again!');

      return null;
    } on TimeoutException {
      CustomSnackBar.error('Something Went Wrong! Try again');

      return null;
    } on http.ClientException {
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> put(String url, Map<String, String> body,
      {int code = 202, int duration = 15, bool showResult = false}) async {
    try {
      final response = await http
          .put(
            Uri.parse(url),
            headers: await ownServerAuth(url),
            body: jsonEncode(body),
          )
          .timeout(Duration(seconds: duration));

      if (showResult) {}

      if (response.statusCode == code) {
        return jsonDecode(response.body);
      } else {
        ErrorResponse res = ErrorResponse.fromJson(jsonDecode(response.body));

        CustomSnackBar.error(res.message.error.toString());

        return null;
      }
    } on SocketException {
      CustomSnackBar.error('Check your Internet Connection and try again!');

      return null;
    } on TimeoutException {
      CustomSnackBar.error('Request Timed out! Try again');

      return null;
    } on http.ClientException {
      return null;
    } catch (e) {
      return null;
    }
  }
}
