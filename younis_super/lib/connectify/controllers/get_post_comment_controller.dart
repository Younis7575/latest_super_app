import 'dart:convert';
import 'dart:math';
import 'package:get/get.dart';

import '../../constants/api.dart';
import '../../fundraising/backend/utils/api_method.dart';
import '../../fundraising/backend/utils/custom_snackbar.dart';
import '../models/get_post_comment_model.dart';

// class GetPostCommentController extends GetxController {
//   // var isLoading = false.obs;
//   var comments = <Data>[].obs;
//
//   // Fetch comments function
//   Future<void> fetchComments(int postId) async {
//     var response = await ApiMethod().get('${Api.baseUrl}/comments/get/$postId');
//     print('API Response: $response');
//
//
//     if (response != null && response is Map<String, dynamic>) {
//         if (response.containsKey('data')) {
//           GetPostCommentModel commentModel = GetPostCommentModel.fromJson(response);
//           if (commentModel.data != null) {
//             comments.assignAll(commentModel.data!);
//           } else {
//             comments.clear(); // Clear comments list if no data
//           }
//
//           CustomSnackBar.success('Comments loaded successfully');
//         } else {
//           CustomSnackBar.error('Failed to load comments: Invalid response structure');
//         }
//       }
//   }
//
// }


class GetPostCommentController extends GetxController {
  var comments = <Data>[].obs;

  // Fetch comments function
  Future<void> fetchComments(int postId) async {
    var response = await ApiMethod().get('${Api.baseUrl}/comments/get/$postId');
    print('API Response: $response');

    if (response != null && response is Map<String, dynamic>) {
      if (response.containsKey('data')) {
        // Parse the response
        try {
          GetPostCommentModel commentModel = GetPostCommentModel.fromJson(response);
          if (commentModel.data != null && commentModel.data!.isNotEmpty) {
            // Assign comments to the observable list
            comments.assignAll(commentModel.data!);
          } else {
            comments.clear(); // Clear comments list if no data
          }
          CustomSnackBar.success('Comments loaded successfully');
        } catch (e) {
          CustomSnackBar.error('Error parsing comments');
        }
      } else {
        CustomSnackBar.error('Failed to load comments: Invalid response structure');
      }
    } else {
      CustomSnackBar.error('Failed to load comments: No response or invalid data');
    }
  }
}
