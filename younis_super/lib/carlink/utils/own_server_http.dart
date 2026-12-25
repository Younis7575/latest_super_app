// package:http for Bike, Carlink and Bike Rental, with our login token on requests to our own server.
// Import it instead of 'package:http/http.dart'; every call stays the same.
import 'dart:convert';

import 'package:fuodz/fundraising/backend/utils/api_method.dart'
    show ownServerAuth;
import 'package:http/http.dart' as http;

export 'package:http/http.dart' hide get, post, MultipartRequest;

Future<http.Response> get(Uri url, {Map<String, String>? headers}) async =>
    http.get(url, headers: {...await ownServerAuth('$url'), ...?headers});

Future<http.Response> post(Uri url,
        {Map<String, String>? headers,
        Object? body,
        Encoding? encoding}) async =>
    http.post(url,
        headers: {...await ownServerAuth('$url'), ...?headers},
        body: body,
        encoding: encoding);

class MultipartRequest extends http.MultipartRequest {
  MultipartRequest(super.method, super.url);

  @override
  Future<http.StreamedResponse> send() async {
    headers.addAll(await ownServerAuth('$url'));
    return super.send();
  }
}
