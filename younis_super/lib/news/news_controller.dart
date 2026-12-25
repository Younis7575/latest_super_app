import 'package:fuodz/constants/keys.dart';
import 'dart:developer';

import 'package:fuodz/banking/core/helper/date_converter.dart';
import 'package:fuodz/news/model/rssModel.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class NewsController extends GetxController {
  var news = NewsModel().obs;
  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
    fetchNews();
  }

  void fetchNews() async {
    // Today's news; early in the day the service may still have nothing, then yesterday's.
    for (var daysAgo = 0; daysAgo < 2; daysAgo++) {
      var date = DateConverter.date(DateTime.now().subtract(Duration(days: daysAgo)));
      try {
        var response = await http.get(
            Uri.parse(
                'https://api.worldnewsapi.com/top-news?source-country=us&language=en&date=$date'),
            headers: {"x-api-key": newsApiKey});
        if (response.statusCode == 200) {
          var result = NewsModel.fromJson(jsonDecode(response.body));
          if (result.topNews?.isNotEmpty ?? false) {
            news.value = result;
            break;
          }
        }
      } catch (e) {
        log('News: $e');
      }
    }
    isLoading = false;
    update();
  }
}
