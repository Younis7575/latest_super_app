import 'package:fuodz/utils/safe.dart';
import 'dart:convert';
import 'package:fuodz/connectify/models/social_post.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart';
import 'package:fuodz/fundraising/backend/utils/custom_snackbar.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class GetSocialPostController extends GetxController {
  var currentIndex = 0;
  var unreadMsgCount = 0;
  var isLoading = false;
  RxInt user_id = 0.obs;
  var comments = [].obs;
  // var image = Rxn<File>();

  void indexChanged(int index) {
    currentIndex = index;
    update();
  }

  TextEditingController titleController = TextEditingController();
  TextEditingController commentTextController = TextEditingController();
  late final int id;

  Rx<File?> _image = Rx<File?>(null);
  File? get image => _image.value;

  final ImagePicker _picker = ImagePicker();

// get image //
  Future<void> getImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      _image.value = File(pickedFile.path);
    } else {
      print('No image selected.');
    }
  }

  var mediaFile = Rx<File?>(null);
  // get file from gallery
  Future<void> getVideo() async {
    final pickedFile = await _picker.pickVideo(source: ImageSource.gallery);

    if (pickedFile != null) {
      mediaFile.value = File(pickedFile.path);
    } else {
      print('No video selected.');
    }
  }

  List<PostData> posts = [];
  List<PostData> allPosts = [];
  List<PostData> reels = [];
  // List<Map<String, dynamic>> comments = <Map<String, dynamic>>[].obs;

// Store Post
  Future storePost(title, image) async {
    try {
      isLoading = true;
      update();
      var user = await AuthServices.getCurrentUser();
      Map<String, String> body = {
        "user_id": user.id.toString(),
        "title": title
      };
      ApiMethod()
          .multipart('${Api.baseUrl}/social_posts/store', body, image, 'image')
          .then((value) {
        print("Response: ${value}");
        getPosts();
        isLoading = false;
        update();
        CustomSnackBar.success('post updated');
      });
    } catch (e) {
      isLoading = false;
      update();
      CustomSnackBar.error('Something went Wrong');
      return null;
    }
    return null;
  }

// Store Reels
  Future storeReel(title, image) async {
    try {
      isLoading = true;
      update();
      var user = await AuthServices.getCurrentUser();
      Map<String, String> body = {
        "user_id": user.id.toString(),
        "title": title
      };
      ApiMethod()
          .multipart('${Api.baseUrl}/real_posts/store', body, image, 'image')
          .then((value) {
        print("Response: ${value}");
        getReels();
        isLoading = false;
        update();
        CustomSnackBar.success('Reel updated');
      });
    } catch (e) {
      isLoading = false;
      update();
      CustomSnackBar.error('Something went Wrong');
      return null;
    }
    return null;
  }

// Update Post
  Future updatePost(int postId, String title, String image) async {
    try {
      isLoading = true;
      update();
      var user = await AuthServices.getCurrentUser();
      Map<String, String> body = {
        "user_id": user.id.toString(),
        "title": title
      };
      if (image != '') {
        ApiMethod()
            .multipart('${Api.baseUrl}/social_posts/update/$postId', body,
                image, 'image')
            .then((value) {
          isLoading = false;
          update();
          CustomSnackBar.success('post updated Successfully');
        });
      } else {
        ApiMethod()
            .put('${Api.baseUrl}/social_posts/update/$postId', body)
            .then((value) {
          isLoading = false;
          update();
          CustomSnackBar.success('post updated');
        });
      }
    } catch (e) {
      isLoading = false;
      update();
      CustomSnackBar.error('Something went Wrong');
      return null;
    }
    return null;
  }

// post Deleted
  Future deletePost(int postId, String title, String image) async {
    try {
      isLoading = true;
      update();
      var user = await AuthServices.getCurrentUser();
      Map<String, String> body = {
        "user_id": user.id.toString(),
        "title": title
      };
      if (image != '') {
        ApiMethod()
            .multipart('${Api.baseUrl}/social_posts/update/$postId', body,
                image, 'image')
            .then((value) {
          isLoading = false;
          update();
          CustomSnackBar.success('post Deleted Successfully');
        });
      } else {
        ApiMethod()
            .delete(
          '${Api.baseUrl}/social_posts/update/$postId',
        )
            .then((value) {
          isLoading = false;
          update();
          CustomSnackBar.success('post Deleted');
        });
      }
    } catch (e) {
      isLoading = false;
      update();
      CustomSnackBar.error('Something went Wrong');
      return null;
    }
    return null;
  }

// store Comments

  Future storeComment(int postId, String comment) async {
    try {
      isLoading = true;
      update();
      var user = await AuthServices.getCurrentUser();
      print('Current user: ${user?.id}');

      // Map<String, String> body = {
      //   "user_id": user.id.toString(),
      //   "post_id": postId.toString(),
      //   "comment": comment
      // };
      Map<String, String> body = {
        "user_id": user.id.toString(),
        "post_id": postId.toString(),
        "comment": comment
      };
      print('Payload for comment submission: $body');

      ApiMethod()
          .post('${Api.baseUrl}/comment_posts/store', body)
          .then((value) {
        isLoading = false;
        update();
        CustomSnackBar.success('Comment added Successfully');
        print(body.toString());
        fetchComments(postId).then((_) => update());
      });
    } catch (e) {
      isLoading = false;
      update();
      CustomSnackBar.error('Something went Wrong');
      return null;
    }
    return null;
  }

  Future<void> fetchComments(int postId) async {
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
      print('Error fetching comments: $e');
    }
  }

  @override
  void onInit() {
    getPosts();
    getReels();
    fetchPosts();
    super.onInit();
  }

  // get user posts
  Future<void> getPosts() async {
    var user = await AuthServices.getCurrentUser();
    var response =
        await http.get(Uri.parse('${Api.baseUrl}/social_posts/get/${user.id}'));
    var jsonResponse = jsonDecode(response.body);
    print(jsonResponse.toString());

    posts = SocialPost.fromJson(jsonResponse).data!;
    update();
    update();
  }

  // get user reels
// get user reels
  Future<void> getReels() async {
    var user = await AuthServices.getCurrentUser();
    var response =
        await http.get(Uri.parse('${Api.baseUrl}/real_posts/get/${user.id}'));
    var jsonResponse = jsonDecode(response.body);
    print(jsonResponse.toString());

    reels = SocialPost.fromJson(jsonResponse).data!;
    update();
    update();
  }
// Future<void> getReel() async {
//   var user = await AuthServices.getCurrentUser();
//   var response = await http.get(Uri.parse('${Api.baseUrl}/real_posts/get/${user.id}'));
//   var jsonResponse = jsonDecode(response.body);
//   print(jsonResponse.toString());
//   print("my response ${response.body}");

//   reels = SocialPost.fromJson(jsonResponse).data!;
//   update();
// }

  // get all users posts

  void fetchPosts() async {
    var response =
        await http.get(Uri.parse('${Api.baseUrl}/all_user_posts/get'));

    if (response.statusCode == 200) {
      var jsonResponse = json.decode(response.body);
      allPosts = SocialPost.fromJson(jsonResponse).data!;
      update();
      update();
      isLoading = false;
    } else { 
      isLoading = false;
    }
  }







  // Track liked status for each post with its postId
  var likedPosts = <int, bool>{}.obs;

  // Like post API call
  Future<void> likePost(int postId) async {
    try {
      var user = await AuthServices.getCurrentUser();
      Map<String, String> body = {
        "post_id": postId.toString(),
        "user_id": user.id.toString(),
      };
      ApiMethod().post('${Api.baseUrl}/like_posts/store', body).then((value) {
        CustomSnackBar.success('Post liked successfully');
        // Update likedPosts map for the specific post
        likedPosts[postId] = true;
        update();
      });
    } catch (e) {
      CustomSnackBar.error('Something went wrong');
    }
  }
  // Dislike post API call
  Future<void> dislikePost(int postId) async {
    try {
      var user = await AuthServices.getCurrentUser();
      Map<String, String> body = {
        "post_id": postId.toString(),
        "user_id": user.id.toString(),
      };
      ApiMethod()
          .post('${Api.baseUrl}/dislike_posts/store', body)
          .then((value) {
        CustomSnackBar.success('Post disliked successfully');
        // Update likedPosts map for the specific post
        likedPosts[postId] = false;
        update();
      });
    } catch (e) {
      CustomSnackBar.error('Something went wrong');
    }
  }

  // Toggle like/dislike for a specific post
  Future<void> likeOrDislikePost(int postId) async {
    if (likedPosts[postId] == true) {
      // If post is already liked, dislike it
      await dislikePost(postId);
    } else {
      // If post is not liked, like it
      await likePost(postId);
    }
  }

// // like post
//   Future<void> likePost(int postId) async {
//     try {
//       // isLoading = true;
//       update();
//       var user = await AuthServices.getCurrentUser();
//       Map<String, String> body = {
//         "post_id": postId.toString(),
//         "user_id": user.id.toString(),
//       };
//       ApiMethod().post('${Api.baseUrl}/like_posts/store', body).then((value) {
//         // isLoading = false;
//         update();
//         CustomSnackBar.success('Post liked successfully');
//       });
//     } catch (e) {
//       // isLoading = false;
//       update();
//       CustomSnackBar.error('Something went wrong');
//       return null;
//     }
//   }
//
// // dislike Post
//   Future<void> dislikePost(int postId) async {
//     try {
//       // isLoading = true;
//       update();
//       var user = await AuthServices.getCurrentUser();
//       Map<String, String> body = {
//         "post_id": postId.toString(),
//         "user_id": user.id.toString(),
//       };
//       ApiMethod()
//           .post('${Api.baseUrl}/dislike_posts/store', body)
//           .then((value) {
//         // isLoading = false;
//         update();
//         CustomSnackBar.success('Post disliked successfully');
//       });
//     } catch (e) {
//       // isLoading = false;
//       update();
//       CustomSnackBar.error('Something went wrong');
//       return null;
//     }
//   }
//
//   RxBool isLiked = false.obs;
//   var likedPosts = <int, bool>{}.obs;
//
//   Future<void> likeOrDislikePost(postId) async {
//     if (isLiked.value) {
//       // Call dislike API
//       await dislikePost(postId);
//       isLiked.value = false;
//     } else {
//       // Call like API
//       await likePost(postId);
//       isLiked.value = true;
//     }
//   }
}
