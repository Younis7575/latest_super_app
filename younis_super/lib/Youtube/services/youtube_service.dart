
import 'package:fuodz/Youtube/plain_title.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class YouTubeService {
  final String apiKey; 

  YouTubeService({required this.apiKey});

  Future<List<Map<String, String>>> fetchSuggestedVideos(String videoId) async {
    final String url =
        'https://www.googleapis.com/youtube/v3/search?relatedToVideoId=$videoId&part=snippet&type=video&key=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      final List<Map<String, String>> videos = [];

      for (var item in jsonData['items']) {
        videos.add({
          'videoId': item['id']['videoId'],
          'title': plainTitle(item['snippet']['title']),
          'thumbnail': item['snippet']['thumbnails']['medium']['url'],
        });
      }
      return videos;
    } else {
      throw Exception('Failed to load suggested videos');
    }
  }

  // New method to fetch comments for the video
  Future<List<Map<String, String>>> fetchComments(String videoId) async {
    final String url =
        'https://www.googleapis.com/youtube/v3/commentThreads?part=snippet&videoId=$videoId&key=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      final List<Map<String, String>> comments = [];

      for (var item in jsonData['items']) {
        comments.add({
          'author': item['snippet']['topLevelComment']['snippet']['authorDisplayName'],
          'text': plainTitle((item['snippet']['topLevelComment']['snippet']['textDisplay'] as String?)
              ?.replaceAll(RegExp(r'<br\s*/?>'), '\n').replaceAll(RegExp(r'<[^>]*>'), '')),
        });
      }
      return comments;
    } else {
      throw Exception('Failed to load comments');
    }
  }

  // New method to fetch video title for the given video ID
  Future<String> fetchVideoTitle(String videoId) async {
    final String url =
        'https://www.googleapis.com/youtube/v3/videos?part=snippet&id=$videoId&key=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      return plainTitle(jsonData['items'][0]['snippet']['title']);
    } else {
      throw Exception('Failed to load video title');
    }
  }
}
