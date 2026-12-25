import 'dart:convert';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;
import 'package:fuodz/zoom/zoom_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ZoomController extends GetxController {
  Future<ZoomMeeting?> createMeeting(String topic, DateTime startTime) async {
    try {
      // The server holds the Zoom account's keys.
      const url = '${Api.host}/api/zoom/meetings';
      var response = await http.post(
        Uri.parse(url),
        headers: {
          ...await ownServerAuth(url),
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "topic": topic,
          "start_time": startTime.toUtc().toIso8601String(),
        }),
      );

      if (response.statusCode == 201) {
        var data = jsonDecode(response.body);
        return ZoomMeeting.fromJson(data);
      } else {
        Fluttertoast.showToast(msg: response.statusCode == 401 ? 'Please login first' : (jsonDecode(response.body)['message'] ?? 'Failed to create meeting'));
        return null;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
      return null;
    }
  }

  void shareMeetingLink(String joinUrl) {
    Share.share("Join the Zoom meeting using this link: $joinUrl");
  }
}
