// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class TVVideoController extends GetxController {
//   var videos = [].obs;
//   var isLoading = false.obs;
//   var apiKey = youtubeApiKey;

//   @override
//   void onInit() {
//     fetchVideos();
//     super.onInit();
//   }

//   Future<void> fetchVideos([String query = '']) async {
//     isLoading.value = true;
//     String searchUrl = 'https://www.googleapis.com/youtube/v3/search?'
//         'part=snippet&type=video&key=$apiKey&q=$query&maxResults=10';

//     try {
//       final response = await http.get(Uri.parse(searchUrl));
//       if (response.statusCode == 200) {
//         var data = json.decode(response.body);
//         videos.value = data['items'];
//       } else {
//         throw Exception('Failed to load videos');
//       }
//     } catch (e) {
//       print(e);
//     } finally {
//       isLoading.value = false;
//     }
//   }
// }
import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/keys.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TVVideoController extends GetxController {
  TVVideoController([this.firstQuery = '']);

  /// what to look for when the page opens, such as the name of a category
  final String firstQuery;
  var videos = [].obs;
  var isLoading = false.obs;
  var apiKey = youtubeApiKey;

  @override
  void onInit() {
    fetchVideos(firstQuery);
    super.onInit();
  }

  Future<void> fetchVideos([String query = '']) async {
    isLoading.value = true;
    String searchUrl = 'https://www.googleapis.com/youtube/v3/search?'
        'part=snippet&type=video&key=$apiKey&q=${Uri.encodeQueryComponent(query)}&maxResults=10';

    try {
      final response = await http.get(Uri.parse(searchUrl));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        videos.value = Safe.list(data['items']);
      } else {
        throw Exception('Failed to load videos');
      }
    } catch (e) {
      print(e);
    } finally {
      isLoading.value = false;
    }
  }
}