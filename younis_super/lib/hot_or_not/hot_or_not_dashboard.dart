
// import 'package:flutter/material.dart';
// import 'package:fuodz/hot_or_not/hot_or_not_controller.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/client/models/vendor_type.dart';

// class HotOrNotDashboard extends StatefulWidget {
//   const HotOrNotDashboard(this.vendorType, {Key? key}) : super(key: key);

//   final VendorType vendorType;

//   @override
//   // ignore: library_private_types_in_public_api
//   _HotOrNotDashboardState createState() => _HotOrNotDashboardState();
// }

// class _HotOrNotDashboardState extends State<HotOrNotDashboard> {
//   final HotOrNotController postController = Get.put(HotOrNotController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Obx(() => Text(postController.isDashboard.value ? 'Dashboard' : 'All Posts')),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.dashboard),
//             onPressed: () {
//               postController.toggleDashboard(); // Toggle between Posts and Dashboard
//             },
//           ),
//         ],
//       ),
//       body: Obx(() {
//         if (postController.isDashboard.value) {
//           // Dashboard View
//           return Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   'Hot Posts: ${postController.hotCount.value}',
//                   style: TextStyle(fontSize: 24, color: Colors.green),
//                 ),
//                 SizedBox(height: 20),
//                 Text(
//                   'UnHot Posts: ${postController.unHotCount.value}',
//                   style: TextStyle(fontSize: 24, color: Colors.red),
//                 ),
//               ],
//             ),
//           );
//         } else {
//           // Posts View
//           if (postController.posts.isEmpty) {
//             return Center(child: CircularProgressIndicator());
//           } else {
//             return ListView.builder(
//               itemCount: postController.posts.length,
//               itemBuilder: (context, index) {
//                 var post = postController.posts[index];
//                 return Card(
//                   color: Colors.transparent,
//                   margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                   child: Padding(
//                     padding: EdgeInsets.all(16),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Title
//                         Text(
//                           post.title ?? 'No Title',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         SizedBox(height: 10),
//                         // Image
//                         if (post.image != null && post.image!.isNotEmpty)
//                           ClipRRect(
//                             borderRadius: BorderRadius.circular(8),
//                             child: Image.network(
//                               post.image!,
//                               width: double.infinity,
//                               height: 150,
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                         SizedBox(height: 10),
//                         // Hot/UnHot Icons
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.end,
//                           children: [
//                             // Hot Button
//                             IconButton(
//                               icon: Icon(
//                                 Icons.thumb_up,
//                                 color: post.hotUnhot == 1 ? Colors.green : Colors.grey,
//                               ),
//                               onPressed: () => postController.votePost(post.id!, 1),
//                             ),
//                             // UnHot Button
//                             IconButton(
//                               icon: Icon(
//                                 Icons.thumb_down,
//                                 color: post.hotUnhot == 0 ? Colors.red : Colors.grey,
//                               ),
//                               onPressed: () => postController.votePost(post.id!, 0),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             );
//           }
//         }
//       }),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/hot_or_not/hot_or_not_controller.dart';
import 'package:get/get.dart';
import 'package:fuodz/client/models/vendor_type.dart';

class HotOrNotDashboard extends StatefulWidget {
  const HotOrNotDashboard(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;

  @override
  // ignore: library_private_types_in_public_api
  _HotOrNotDashboardState createState() => _HotOrNotDashboardState();
}

class _HotOrNotDashboardState extends State<HotOrNotDashboard> {
  final HotOrNotController postController = Get.put(HotOrNotController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        foregroundColor: PaintColor.textColor,
        title: Obx(() => Text(postController.isDashboard.value ? 'Dashboard' : 'All Posts')),
        actions: [
          IconButton(
            icon: Icon(Icons.dashboard),
            onPressed: () {
              postController.toggleDashboard(); // Toggle between Posts and Dashboard
            },
          ),
        ],
      ),
      body: Obx(() {
        if (postController.isDashboard.value) {
          // Dashboard View
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Liked Posts: ${postController.hotCount.value}',
                  style: TextStyle(fontSize: 24, color: Colors.green),
                ),
                SizedBox(height: 20),
                Text(
                  'Disliked Posts: ${postController.unHotCount.value}',
                  style: TextStyle(fontSize: 24, color: Colors.red),
                ),
              ],
            ),
          );
        } else {
          // Posts View
          if (postController.posts.isEmpty) {
            return Center(child: CircularProgressIndicator());
          } else {
            return ListView.builder(
              itemCount: postController.posts.length,
              itemBuilder: (context, index) {
                var post = postController.posts[index];
                return Card(
                  color: PaintColor.appBarColor,
                  margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Padding(
                    padding: EdgeInsets.all(16), 
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          post.title ?? 'No Title',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        // Image
                        if (post.image != null && post.image!.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              // post.image!,
                               '${Api.webURL}/assets/uploads/social_posts/' +
                                  '${post.image}',
                              width: double.infinity,
                              height: 150,
                              fit: BoxFit.cover,
                            ),
                          ),
                        SizedBox(height: 10),
                        // Like/Dislike Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Like Button
                            IconButton(
                              icon: Icon(
                                Icons.thumb_up,
                                color: post.hotUnhot == 1 ? Colors.green : Colors.grey,
                              ),
                              onPressed: () => postController.votePost(post.id!, 1),
                            ),
                            SizedBox(width: 10), // Spacing between buttons
                            // Dislike Button
                            IconButton(
                              icon: Icon(
                                Icons.thumb_down,
                                color: post.hotUnhot == 0 ? Colors.red : Colors.grey,
                              ),
                              onPressed: () => postController.votePost(post.id!, 0),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        }
      }),
    );
  }
}