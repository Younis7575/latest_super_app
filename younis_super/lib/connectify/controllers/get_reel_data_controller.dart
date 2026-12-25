import 'dart:convert';
import 'package:fuodz/connectify/models/getStoreReelModel.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:fuodz/fundraising/backend/utils/api_method.dart';
import 'package:fuodz/fundraising/backend/utils/custom_snackbar.dart';

class ReelController extends GetxController {
  Rx<Data?> reelsData = Rx<Data?>(null);
  RxList<Datum> neReel = <Datum>[].obs;
  var likedPosts = <int, bool>{}.obs;

  // Fetch reels for the current user
  Future<void> fetchReels() async {
    var user = await AuthServices.getCurrentUser();
    var response = await http.get(Uri.parse('${Api.baseUrl}/real_posts/get/${user.id}'));

    if (response.statusCode == 200) {
      var jsonResponse = jsonDecode(response.body);
      reelsData.value = GetReelModel.fromJson(jsonResponse).data;

      // Update neReel with the fetched data
      if (reelsData.value != null && reelsData.value!.data != null) {
        neReel.value = reelsData.value!.data!.cast<Datum>();
      }
    } else {
      print('Failed to load reels');
    }
  }

  // Like post API call
  Future<void> likeReel(int postId) async {
    try {
      var user = await AuthServices.getCurrentUser();
      Map<String, String> body = {
        "post_id": postId.toString(),
        "user_id": user.id.toString(),
      };
      await ApiMethod().post('${Api.baseUrl}/like_reals/store', body);
      CustomSnackBar.success('Reel liked successfully');

      // Update likedPosts map and totalLikes for the specific post
      likedPosts[postId] = true;
      updatePostLikeCount(postId, true); // Update the like count for the reel
    } catch (e) {
      CustomSnackBar.error('Something went wrong');
    }
  }

  // Dislike post API call
  Future<void> dislikeReel(int postId) async {
    try {
      var user = await AuthServices.getCurrentUser();
      Map<String, String> body = {
        "post_id": postId.toString(),
        "user_id": user.id.toString(),
      };
      await ApiMethod().post('${Api.baseUrl}/unlike_reals/store', body);
      CustomSnackBar.success('Reel disliked successfully');

      // Update likedPosts map and totalLikes for the specific post
      likedPosts[postId] = false;
      updatePostLikeCount(postId, false); // Update the like count for the reel
    } catch (e) {
      CustomSnackBar.error('Something went wrong');
    }
  }

  // Toggle like/dislike for a specific post
  Future<void> likeOrDislikeReel(int postId) async {
    if (likedPosts[postId] == true) {
      await dislikeReel(postId);
    } else {
      await likeReel(postId);
    }
  }

  // Update the total like count in the neReel list
  void updatePostLikeCount(int postId, bool isLiked) {
    var reel = neReel.firstWhere((element) => element.id == postId);
    if (isLiked) {
      reel.totalLike = (reel.totalLike ?? 0) + 1; // Increment like count
    } else {
      reel.totalLike = (reel.totalLike ?? 1) - 1; // Decrement like count
    }
    neReel.refresh();
  }
}
