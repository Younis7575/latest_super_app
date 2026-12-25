import 'package:fuodz/fundraising/backend/utils/api_method.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/hot_or_not/hot_or_not_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert'; 

class HotOrNotController extends GetxController {
  var posts = <Data>[].obs;
  var hotCount = 0.obs;
  var unHotCount = 0.obs;
  var isDashboard = false.obs; // To toggle between Posts and Dashboard

  @override
  void onInit() {
    fetchPosts();
    super.onInit();
  }

  // Fetch all posts from the API
  Future<void> fetchPosts() async {
    final response = await http.get(Uri.parse('${Api.host}/api/all_user_posts/get'),
        headers: await ownServerAuth('${Api.host}/api/all_user_posts/get'));
    print("Fetch post  ${response.body}");
    if (response.statusCode == 200) {
      var jsonData = json.decode(response.body);
      var hotOrNotModel = HotOrNotModel.fromJson(jsonData);
      posts.assignAll(hotOrNotModel.data ?? []);
      updateCounts();
    } else {
      throw Exception('Failed to load posts');
    }
  }

  // Vote for a post (Hot or UnHot)
  Future<void> votePost(int postId, int vote) async {
    final endpoint = vote == 1
        ? '${Api.host}/api/like_hotposts/store'
        : '${Api.host}/api/dislike_hotposts/store';

    final response = await http.post(
      Uri.parse(endpoint),
      headers: await ownServerAuth(endpoint),
      body: {'post_id': postId.toString()},
    );
    print("VotePost $response");

    if (response.statusCode == 200) {
      var post = posts.firstWhere((p) => p.id == postId);
      post.hotUnhot = vote;
      posts.refresh();
      updateCounts();
    } else {
      throw Exception('Failed to vote');
    }
  }

  // Update Hot and UnHot counts
  void updateCounts() {
    hotCount.value = posts.where((post) => post.hotUnhot == 1).length;
    unHotCount.value = posts.where((post) => post.hotUnhot == 0).length;
  }

  // Toggle between Posts and Dashboard
  void toggleDashboard() {
    isDashboard.toggle();
  }
}