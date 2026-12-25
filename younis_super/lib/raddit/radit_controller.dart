
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/Twitter/post_api.dart';
import 'package:fuodz/raddit/radit_model.dart';

class RaditPostController extends GetxController {
  final _api = PostApi('reddit');
  var posts = <RaditPostModel>[].obs;
  var isLoading = true.obs;
  var after = ''; // For pagination
  var isFetchingMore = false.obs; // To track if more posts are being fetched
    final commentController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchPosts();
  }

    @override
  void onClose() {
    commentController.dispose(); // Dispose the controller
    super.onClose();
  }

  // Fetch initial posts or refresh posts
  Future<void> fetchPosts({bool refresh = false}) async {
    try {
      if (refresh) {
        after = ''; // Reset pagination
        posts.clear(); // Clear existing posts
      }

      // Reddit no longer answers without an account of its own, so the topics are on our server.
      final data = await _api.all();
      final comments = data.where((e) => e['linkedTweetId'] != null);
      posts.assignAll(data.where((e) => e['linkedTweetId'] == null).map((post) =>
          RaditPostModel.fromServer(post, [
            for (final c in comments)
              if (c['linkedTweetId'] == post['tweetId']) '${c['userShortName']}: ${c['description']}'
          ])));
    } catch (e) {
      print('Error: $e');
    } finally {
      isLoading(false);
      isFetchingMore(false);
    }
  }

  // Load more posts when user scrolls
  Future<void> loadMorePosts() async {
    if (isFetchingMore.value || after.isEmpty) return; // Prevent duplicate calls

    isFetchingMore(true);
    await fetchPosts();
  }

  Future<void> upvotePost(String id) => _vote(id, up: true);

  Future<void> downvotePost(String id) => _vote(id, up: false);

  /// One vote per user; tapping the same thumb again takes it back.
  Future<void> _vote(String id, {required bool up}) async {
    final post = posts.firstWhere((post) => post.id == id);
    final liked = up && !post.isUpvoted, disliked = !up && !post.isDownvoted;
    if (await _api.vote(int.parse(id), up: liked, down: disliked) == 0) return;
    post.setVote(up: liked, down: disliked);
    posts.refresh();
  }

  Future<void> addComment(String id, String comment) async {
    if (await _api.add({'linkedTweetId': int.parse(id), 'description': comment}) == 0) return;
    await fetchPosts();
  }
}
