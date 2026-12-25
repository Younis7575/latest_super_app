import 'dart:convert';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;
import 'package:http/http.dart' as http;

/// Posts of the Twitter, Instagram and Reddit mini apps on our own server, shared by all users.
class PostApi {
  PostApi(String app) : _url = '${Api.host}/api/feed/$app/posts';

  final String _url;

  Future<List<Map<String, dynamic>>> all() async {
    final data = await _send('GET', _url);
    return ((data?['data'] as List?) ?? []).cast<Map<String, dynamic>>();
  }

  /// Id of the new post, or 0 when the server did not take it (the reason has been shown).
  Future<int> add(Map<String, dynamic> post) async =>
      (await _send('POST', _url, post))?['tweetId'] ?? 0;

  Future<int> mark(int id, {required bool liked, required bool reposted, required bool saved}) async =>
      await _send('PUT', '$_url/$id', {'isLiked': liked, 'isRetweeted': reposted, 'isFavorited': saved}) == null ? 0 : 1;

  Future<int> vote(int id, {required bool up, required bool down}) async =>
      await _send('PUT', '$_url/$id', {'isLiked': up, 'isDownvoted': down}) == null ? 0 : 1;

  Future<int> hide(int id) async => await _send('DELETE', '$_url/$id') == null ? 0 : 1;

  Future<Map<String, dynamic>?> _send(String method, String url, [Map<String, dynamic>? body]) async {
    try {
      final request = http.Request(method, Uri.parse(url))
        ..headers.addAll({...await ownServerAuth(url), 'Accept': 'application/json', 'Content-Type': 'application/json'});
      if (body != null) request.body = jsonEncode(body);
      final response = await http.Response.fromStream(await request.send().timeout(const Duration(seconds: 20)));
      if (response.statusCode == 401) {
        Fluttertoast.showToast(msg: 'Please login first');
        return null;
      }
      final Map<String, dynamic> data = jsonDecode(response.body);
      if (response.statusCode < 300) return data;
      Fluttertoast.showToast(msg: data['message'] ?? 'Something went wrong');
    } catch (e) {
      print('Posts: $e');
      Fluttertoast.showToast(msg: 'Could not reach the server');
    }
    return null;
  }
}
