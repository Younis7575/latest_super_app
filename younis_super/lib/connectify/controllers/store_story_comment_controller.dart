import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart';
import 'package:fuodz/fundraising/backend/utils/custom_snackbar.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StoryCommentController extends GetxController {
  var isLoading = false;
  RxInt user_id = 0.obs;
  var comments = [].obs;


  Future StoreStoryComment(int postId, String comment) async {
    try {
      isLoading = true;
      update();
      var user = await AuthServices.getCurrentUser();
      Map<String, String> body = {
        "user_id": user.id.toString(),
        "post_id": postId.toString(),
        "comment": comment
      };
      ApiMethod()
          .post('${Api.baseUrl}/stories_posts_comment/store', body)
          .then((value) {
        isLoading = false;
        update();
        CustomSnackBar.success('Story Comment added Successfully');
        print(body.toString());
        fetchStoryComments(postId).then((_) => update());
      });
    } catch (e) {
      isLoading = false;
      update();
      CustomSnackBar.error('Story Something went Wrong');
      return null;
    }
    return null;
  }

  Future<void> fetchStoryComments(int postId) async {
    try {
      var response =
      await http.get(Uri.parse('${Api.baseUrl}/comments/get/$postId'));
      if (response.statusCode == 200) {
        var jsonResponse = jsonDecode(response.body);
        comments.clear();
        comments.addAll(Safe.list(jsonResponse));
        print('Comments: $comments');
        update();
      }
    } catch (e) {
      print('Story Error fetching comments: $e');
    }
  }
}
