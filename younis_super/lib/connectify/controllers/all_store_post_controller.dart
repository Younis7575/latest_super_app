// import 'package:fuodz/connectify/models/social_post.dart';
// import 'package:fuodz/constants/api.dart';
// import 'package:fuodz/services/auth.service.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';  


// class SocialPostController extends GetxController {
//   var posts = <PostData>[].obs;
//   var isLoading = false.obs;

//   @override
//   void onInit() {
//     super.onInit();
//     getPosts();
//   }

//   Future<void> getPosts() async {
//     var user = await AuthServices.getCurrentUser();
//     try {
//       isLoading(true);
//       var response = await http.get(Uri.parse('${Api.baseUrl}/social_posts/get/${user.id}'));
//       if (response.statusCode == 200) {
//         var jsonResponse = jsonDecode(response.body);
//         print('API Response: $jsonResponse'); // Debug print
//         var socialPost = SocialPost.fromJson(jsonResponse);
//         posts.value = socialPost.data!;
//         print('Posts Loaded: ${posts.length}'); // Debug print
//       } else {
//         throw Exception('Failed to load data');
//       }
//     } catch (e) {
//       print('Error: $e'); // Debug print
//     } finally {
//       isLoading(false);
//     }
//   }
// }
