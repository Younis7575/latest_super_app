import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/keys.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PodcastVideoController extends GetxController {
  var podcastVideos = [].obs; // List to store podcast videos
  var isLoading = false.obs; // Loading state
  var apiKey = youtubeApiKey; // Replace with your YouTube API key

  // List of podcast categories
  final List<Map<String, dynamic>> podcastCategories = [
    {'name': 'Tech Podcasts', 'query': 'tech podcast'},
    {'name': 'Health Podcasts', 'query': 'health podcast'},
    {'name': 'Business Podcasts', 'query': 'business podcast'},
    {'name': 'Comedy Podcasts', 'query': 'comedy podcast'},
    {'name': 'Education Podcasts', 'query': 'education podcast'},
  ];

  @override
  void onInit() {
    fetchPodcastVideos();
    super.onInit();
  }

  // Fetch podcast videos based on category
  Future<void> fetchPodcastVideos([String categoryQuery = 'podcast']) async {
    isLoading.value = true;
    String searchUrl = 'https://www.googleapis.com/youtube/v3/search?'
        'part=snippet&type=video&key=$apiKey&q=$categoryQuery&maxResults=10';

    try {
      final response = await http.get(Uri.parse(searchUrl));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        podcastVideos.value = Safe.list(data['items']);
      } else {
        throw Exception('Failed to load podcast videos');
      }
    } catch (e) {
      print('Error fetching podcast videos: $e');
    } finally {
      isLoading.value = false;
    }
  }
}