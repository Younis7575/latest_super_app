import 'package:fuodz/utils/safe.dart';
import 'package:flutter/material.dart' show Colors;
import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../helper/enum.dart';
import '../helper/enum_linking.dart';
import '../helper/localization_strings.dart';
import '../util/shared_prefs.dart';
import 'network_constant.dart';
export 'api_param_model.dart';
export 'api_response_model.dart';
export 'network_constant.dart';

class ApiResponse {
  bool? success;
  dynamic data;
  String? message;

  ApiResponse();

  factory ApiResponse.fromJson(dynamic json) {
    ApiResponse model = ApiResponse();
    model.success = json['status'] == 200;
    model.data = json['data'];
    model.message = json['message'];

    if (model.success != true &&
        model.data != null &&
        model.message?.isEmpty == true) {
      var errors = model.data['errors'];
      if (errors != null) {
        var messages = model.data['errors']?['message'];
        if (messages != null) {
          model.message = (messages as List).first;
        } else {
          if (model.data['errors'] is Map) {
            List errors = Safe.list((model.data['errors'] as Map).values.first);
            model.message = errors.first;
          }
        }
      }
    }

    return model;
  }
}

class ApiWrapper {
  final JsonDecoder _decoder = const JsonDecoder();

  Future<ApiResponse?> getApiWithoutToken({required String url}) async {
    String urlString = '${NetworkConstantsUtil.baseUrl}$url';

    return http.get(Uri.parse(urlString)).then((http.Response response) async {
      dynamic data = _decoder.convert(response.body);
      Get.back();
      log(data.toString());
      if (data['status'] == 401 && data['data'] == null) {
        //Get.offAll(() => LoginForExpiredToken());
      } else {
        return ApiResponse.fromJson(data);
      }
      return null;
    });
  }

  Future<ApiResponse?> getApi({required String url}) async {
    String? authKey = await SharedPrefs().getAuthorizationKey();
    String urlString = '${NetworkConstantsUtil.baseUrl}$url';

    return http.get(Uri.parse(urlString), headers: {
      "Authorization": "Bearer ${authKey}"
    }).then((http.Response response) async {
      dynamic data = _decoder.convert(response.body);
      Get.back();
      log(data.toString());
      if (data['status'] == 401 && data['data'] == null) {
        //Get.offAll(() => LoginForExpiredToken());
      } else {
        return ApiResponse.fromJson(data);
      }
      return null;
    });
  }

  Future<ApiResponse?> postApi(
      {required String url, required dynamic param}) async {
    String? authKey = await SharedPrefs().getAuthorizationKey();
    //  Get.snackbar('',  loadingString.tr);

    String urlString = '${NetworkConstantsUtil.baseUrl}$url';

    return http.post(Uri.parse(urlString), body: jsonEncode(param), headers: {
      "Authorization": "Bearer ${authKey!}",
      'Content-Type': 'application/json'
    }).then((http.Response response) async {
      dynamic data = _decoder.convert(response.body);

      // Get.back();
      if (data['status'] == 401 && data['data'] == null) {
        // Get.offAll(() => LoginForExpiredToken());
      } else {
        return ApiResponse.fromJson(data);
      }
      return null;
    });
  }

  Future<ApiResponse?> putApi(
      {required String url, required dynamic param}) async {
    String? authKey = await SharedPrefs().getAuthorizationKey();
    Get.snackbar('', loadingString.tr, colorText: Colors.white, backgroundColor: Colors.black87);

    // print(url);
    // print(param);
    // print("Bearer ${authKey!}");

    return http.put(Uri.parse('${NetworkConstantsUtil.baseUrl}$url'),
        body: jsonEncode(param),
        headers: {
          "Authorization": "Bearer ${authKey!}",
          'Content-Type': 'application/json'
        }).then((http.Response response) async {
      dynamic data = _decoder.convert(response.body);
      Get.back();
      if (data['status'] == 401 && data['data'] == null) {
        // Get.offAll(() => LoginForExpiredToken());
      } else {
        return ApiResponse.fromJson(data);
      }
      return null;
    });
  }

  Future<ApiResponse?> deleteApi({required String url}) async {
    String? authKey = await SharedPrefs().getAuthorizationKey();
    Get.snackbar('', loadingString.tr, colorText: Colors.white, backgroundColor: Colors.black87);

    return http.delete(Uri.parse('${NetworkConstantsUtil.baseUrl}$url'),
        headers: {
          "Authorization": "Bearer $authKey",
          'Content-Type': 'application/json'
        }).then((http.Response response) async {
      dynamic data = _decoder.convert(response.body);
      Get.back();
      if (data['status'] == 401 && data['data'] == null) {
        // Get.offAll(() => LoginForExpiredToken());
      } else {
        return ApiResponse.fromJson(data);
      }
      return null;
    });
  }

  Future<ApiResponse?> postApiWithoutToken(
      {required String url, required dynamic param}) async {
    //  Get.snackbar('',  loadingString.tr);

    return http
        .post(Uri.parse('${NetworkConstantsUtil.baseUrl}$url'), body: param)
        .then((http.Response response) async {
      dynamic data = _decoder.convert(response.body);

      // Get.back();
      if (data['status'] == 401 && data['data'] == null) {
        // Get.offAll(() => LoginForExpiredToken());
      } else {
        return ApiResponse.fromJson(data);
      }
      return null;
    });
  }

  Future<ApiResponse?> multipartImageUpload(
      {required String url, required Uint8List imageFileData}) async {
    Get.snackbar('', loadingString.tr, colorText: Colors.white, backgroundColor: Colors.black87);

    String? authKey = await SharedPrefs().getAuthorizationKey();
    var postUri = Uri.parse('${NetworkConstantsUtil.baseUrl}$url');
    var request = http.MultipartRequest("POST", postUri);
    request.headers.addAll({"Authorization": "Bearer ${authKey!}"});

    request.files.add(http.MultipartFile.fromBytes('imageFile', imageFileData,
        filename: '${DateTime.now().toIso8601String()}.jpg',
        contentType: MediaType('image', 'jpg')));

    return request.send().then((response) async {
      final respStr = await response.stream.bytesToString();
      Get.back();

      dynamic data = _decoder.convert(respStr);

      // if (data['status'] == 401 && data['data'] == null) {
      //   // Get.offAll(() => LoginForExpiredToken());
      // } else {
      return ApiResponse.fromJson(data);
      // }
    });
  }

  Future<ApiResponse?> uploadFile(
      {required String file,
      required GalleryMediaType mediaType,
      required UploadMediaType type,
      required String url}) async {
    Get.snackbar('', loadingString.tr, colorText: Colors.white, backgroundColor: Colors.black87);

    var request = http.MultipartRequest(
        'POST', Uri.parse('${NetworkConstantsUtil.baseUrl}$url'));
    String? authKey = await SharedPrefs().getAuthorizationKey();
    request.headers.addAll({"Authorization": "Bearer ${authKey!}"});
    request.fields.addAll({'type': uploadMediaTypeId(type).toString()});
    if (mediaType == GalleryMediaType.video) {
      request.files.add(await http.MultipartFile.fromPath('mediaFile', file,
          contentType: MediaType('video', 'mp4')));
    } else {
      request.files.add(await http.MultipartFile.fromPath('mediaFile', file));
    }
    var res = await request.send();
    var responseData = await res.stream.toBytes();
    var responseString = String.fromCharCodes(responseData);
    dynamic data = _decoder.convert(responseString);

    Get.back();
    if (data['status'] == 401 && data['data'] == null) {
      // Get.offAll(() => LoginForExpiredToken());
    } else {
      return ApiResponse.fromJson(data);
    }
    return null;
  }

  Future<ApiResponse?> uploadPostFile(
      {required String file,
      required GalleryMediaType mediaType,
      required String url}) async {
    var request = http.MultipartRequest(
        'POST', Uri.parse('${NetworkConstantsUtil.baseUrl}$url'));
    String? authKey = await SharedPrefs().getAuthorizationKey();
    request.headers.addAll({"Authorization": "Bearer ${authKey!}"});

    if (mediaType == GalleryMediaType.video) {
      request.files.add(await http.MultipartFile.fromPath('filenameFile', file,
          contentType: MediaType('video', 'mp4')));
    } else if (mediaType == GalleryMediaType.audio) {
      request.files.add(await http.MultipartFile.fromPath('filenameFile', file,
          contentType: MediaType('audio', 'mp3')));
    } else {
      request.files.add(await http.MultipartFile.fromPath('filenameFile', file,
          contentType: MediaType('image', 'png')));
    }

    var res = await request.send();
    var responseData = await res.stream.toBytes();
    var responseString = String.fromCharCodes(responseData);
    dynamic data = _decoder.convert(responseString);

    return ApiResponse.fromJson(data);
  }
}
