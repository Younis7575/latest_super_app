import 'package:fuodz/connectify/stories_data/check_model.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:fuodz/fundraising/backend/utils/api_method.dart';
import 'package:fuodz/fundraising/backend/utils/custom_snackbar.dart';


// class CheckController extends GetxController {
//   CheckModel? storeStoryModel;
//   bool isLoading = true;
//   var likedPosts = <int, bool>{}.obs;
//   RxList<Data> stories = <Data>[].obs;
//
//   // Fetch story by user ID
//   Future<void> fetchStoreStory(int userId) async {
//     try {
//       var user = await AuthServices.getCurrentUser();
//       var response = await http.get(Uri.parse('${Api.baseUrl}/stories_posts/get/${user.id}'));
//
//       if (response.statusCode == 200) {
//         var jsonData = json.decode(response.body);
//         storeStoryModel = CheckModel.fromJson(jsonData);
//
//         // Populate stories
//         if (storeStoryModel != null && storeStoryModel!.data != null) {
//           stories.value = storeStoryModel!.data!;
//         }
//       } else {
//         print('Failed to load stories');
//       }
//     } catch (e) {
//       print('Error: $e');
//     } finally {
//       isLoading = false;
//       update(); // Notify the UI to update when data is fetched
//     }
//   }
//
//
//
//   Future<void> likeStory(int postId) async {
//     try {
//       var user = await AuthServices.getCurrentUser();
//       Map<String, String> body = {
//         "post_id": postId.toString(),
//         "user_id": user.id.toString(),
//       };
//       await ApiMethod().post('${Api.baseUrl}/like_stories/store', body);
//       CustomSnackBar.success('Story liked successfully');
//
//       // Update likedPosts map and totalLikes for the specific post
//       likedPosts[postId] = true;
//       updateStoryLikeCount(postId, true);
//     } catch (e) {
//       CustomSnackBar.error('Something went wrong');
//     }
//   }
//
//   // Dislike post API call
//   Future<void> dislikeStory(int postId) async {
//     try {
//       var user = await AuthServices.getCurrentUser();
//       Map<String, String> body = {
//         "post_id": postId.toString(),
//         "user_id": user.id.toString(),
//       };
//       await ApiMethod().post('${Api.baseUrl}/unlike_stories/store', body);
//       CustomSnackBar.success('Story disliked successfully');
//
//       // Update likedPosts map and totalLikes for the specific post
//       likedPosts[postId] = false;
//       updateStoryLikeCount(postId, false); // Update the like count for the reel
//     } catch (e) {
//       CustomSnackBar.error('Something went wrong');
//     }
//   }
//
//   // Toggle like/dislike for a specific post
//   Future<void> likeOrDislikeStory(int postId) async {
//     if (likedPosts[postId] == true) {
//       await dislikeStory(postId);
//     } else {
//       await likeStory(postId);
//     }
//   }
//
//   // Update the total like count in the neReel list
//   void updateStoryLikeCount(int postId, bool isLiked) {
//     var story = stories.firstWhere((element) => element.id == postId);
//     if (isLiked) {
//       story.totalLike = (story.totalLike ?? 0) + 1; // Increment like count
//     } else {
//       story.totalLike = (story.totalLike ?? 1) - 1; // Decrement like count
//     }
//     stories.refresh(); // Refresh the list to update UI
//   }
//
//
//   @override
//   void onInit() {
//     super.onInit();
//   }
// }



class CheckController extends GetxController {
  CheckModel? storeStoryModel;
  bool isLoading = true;
  var likedPosts = <int, bool>{}.obs;
  RxList<Data> stories = <Data>[].obs;

  // Fetch story by user ID
  Future<void> fetchStoreStory(int userId) async {
    // try {
      var user = await AuthServices.getCurrentUser();
      var response = await http.get(Uri.parse('${Api.baseUrl}/stories_posts/get/${user.id}'));
     print("Story sent ${response.body}");
     print("Story sent $user");
      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        storeStoryModel = CheckModel.fromJson(jsonData);

        // Populate stories
        if (storeStoryModel != null && storeStoryModel!.data != null) {
          stories.value = storeStoryModel!.data!;
        }
      } else {
        print('Failed to load stories');
      }
    // } catch (e) {
    //   print('Error: $e');
    // } finally {
      isLoading = false;
      update(); // Notify the UI to update when data is fetched
    // }
  }

  Future<void> likeStory(int postId) async {
    try {
      var user = await AuthServices.getCurrentUser();
      Map<String, String> body = {
        "post_id": postId.toString(),
        "user_id": user.id.toString(),
      };
      await ApiMethod().post('${Api.baseUrl}/like_stories/store', body);
      CustomSnackBar.success('Story liked successfully');

      // Update likedPosts map and totalLikes for the specific post
      likedPosts[postId] = true; // Set as liked
      updateStoryLikeCount(postId, true); // Update like count
    } catch (e) {
      CustomSnackBar.error('Something went wrong');
    }
  }

  Future<void> dislikeStory(int postId) async {
    try {
      var user = await AuthServices.getCurrentUser();
      Map<String, String> body = {
        "post_id": postId.toString(),
        "user_id": user.id.toString(),
      };
      await ApiMethod().post('${Api.baseUrl}/unlike_stories/store', body);
      CustomSnackBar.success('Story disliked successfully');

      // Update likedPosts map and totalLikes for the specific post
      likedPosts[postId] = false; // Set as not liked
      updateStoryLikeCount(postId, false); // Update like count
    } catch (e) {
      CustomSnackBar.error('Something went wrong');
    }
  }

  // Toggle like/dislike for a specific post
  Future<void> likeOrDislikeStory(int postId) async {
    if (likedPosts[postId] == true) {
      await dislikeStory(postId);
    } else {
      await likeStory(postId);
    }
    // Update the UI
    update(); // Notify the UI to reflect changes
  }

  // Update the total like count in the stories list
  void updateStoryLikeCount(int postId, bool isLiked) {
    var story = stories.firstWhere((element) => element.id == postId);
    if (isLiked) {
      story.totalLike = (story.totalLike ?? 0) + 1; // Increment like count
    } else {
      story.totalLike = (story.totalLike ?? 1) - 1; // Decrement like count
    }
    stories.refresh(); // Refresh the list to update UI
  }

  @override
  void onInit() {
    super.onInit();
  }
}
