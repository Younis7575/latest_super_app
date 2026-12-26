
// import 'package:flutter/material.dart';
// import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/raddit/radit_controller.dart';
// import 'package:fuodz/raddit/radit_model.dart';

// class RaditPostWidget extends StatelessWidget {
//   final RaditPostModel post;

//   RaditPostWidget({required this.post});

//   @override
//   Widget build(BuildContext context) {
//     final RaditPostController postController = Get.find();

//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: CustomPaint(
//         painter: CustomLawyerCard(),
//         child: Card(
//           color: Colors.transparent,
//           margin: EdgeInsets.all(8),
//           child: Padding(
//             padding: EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Category
//                 Text(
//                   post.category,
//                   style: TextStyle(
//                     color: Colors.blue,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 SizedBox(height: 8),
//                 // Title
//                 Text(
//                   post.title,
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 SizedBox(height: 8),
//                 // Author
//                 Text(
//                   'Posted by ${post.author}',
//                   style: TextStyle(color: Colors.grey),
//                 ),
//                 SizedBox(height: 8),
//                 // Image (if available)
//                 if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
//                   Image.network(
//                     post.imageUrl!,
//                     height: 200,
//                     width: double.infinity,
//                     fit: BoxFit.cover,
//                   ),
//                 SizedBox(height: 8),
//                 // Content
//                 Text(post.content),
//                 SizedBox(height: 16),
//                 // Upvote, Downvote, and Comment Buttons
//                 Row(
//                   children: [
//                     IconButton(
//                       icon: Icon(Icons.thumb_up),
//                       onPressed: () => postController.upvotePost(post.id),
//                     ),
//                     Text(post.upvotes.toString()),
//                     SizedBox(width: 16),
//                     IconButton(
//                       icon: Icon(Icons.thumb_down),
//                       onPressed: () => postController.downvotePost(post.id),
//                     ),
//                     Text(post.downvotes.toString()),
//                     Spacer(),
//                     IconButton(
//                       icon: Icon(Icons.comment),
//                       onPressed: () {
//                         // Show comments in a bottom sheet
//                         Get.bottomSheet(
//                           Container(
//                             color: Colors.white,
//                             padding: EdgeInsets.all(16),
//                             child: Column(
//                               children: [
//                                 Text(
//                                   'Comments',
//                                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                                 ),
//                                 SizedBox(height: 8),
//                                 Expanded(
//                                   child: ListView.builder(
//                                     itemCount: post.comments.length,
//                                     itemBuilder: (context, index) {
//                                       return ListTile(
//                                         title: Text(post.comments[index].toString()),
//                                       );
//                                     },
//                                   ),
//                                 ),
//                                 TextField(
//                                   decoration: InputDecoration(
//                                     hintText: 'Add a comment...',
//                                   ),
//                                   onSubmitted: (comment) {
//                                     postController.addComment(post.id, comment);
//                                     Get.back();
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:timeago/timeago.dart' as timeago;
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:get/get.dart';
import 'package:fuodz/raddit/radit_controller.dart';
import 'package:fuodz/raddit/radit_model.dart';

class RaditPostWidget extends StatelessWidget {
  final RaditPostModel post;

  RaditPostWidget({required this.post});

  @override
  Widget build(BuildContext context) {
    final RaditPostController postController = Get.find();

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CutCard(
        painter: CustomLawyerCard(),
        child: Card(
          color: Colors.transparent,
          margin: EdgeInsets.all(8),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Author Info with Avatar and Time
                Row(
                  children: [
                    // Circular Avatar
                    CircleAvatar(
                      backgroundColor: Colors.grey.shade800,
                      foregroundImage: post.authorPhoto.isEmpty ? null : NetworkImage(post.authorPhoto),
                      radius: 20,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    SizedBox(width: 8),
                    // Author Name and Time
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.author,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          post.createdAt == null ? '' : timeago.format(post.createdAt!),
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    // Share Button
                    IconButton(
                      icon: Icon(Icons.share),
                      onPressed: () {
                        // Add share functionality
                        print('Share post: ${post.id}');
                      },
                    ),
                  ],
                ),
                SizedBox(height: 16),
                // Post Title
                Text(
                  post.title,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                // Post Content
                Text(post.content),
                SizedBox(height: 8),
                // Post Image (if available)
                if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      post.imageUrl!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                SizedBox(height: 16),
                // Like, Dislike, and Comment Buttons
                Row(
                  children: [
                    // Like Button
                    IconButton(
                      icon: Icon(Icons.thumb_up,color: Colors.white,),
                      onPressed: () => postController.upvotePost(post.id),
                    ),
                    Text(post.upvotes.toString()),
                    SizedBox(width: 16),
                    // Dislike Button
                    IconButton(
                      icon: Icon(Icons.thumb_down,color: Colors.white,),
                      onPressed: () => postController.downvotePost(post.id),
                    ),
                    Text(post.downvotes.toString()),
                    Spacer(),
                    // Comment Button
                    IconButton(
                      icon: Icon(Icons.comment,color: Colors.white,),
                      onPressed: () {
                        // Show comments in a bottom sheet
                        Get.bottomSheet(
                          Container(
                            color: Color(0xFF212122),
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  'Comments',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 8),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: post.comments.length,
                                    itemBuilder: (context, index) {
                                      return ListTile(
                                        leading: CircleAvatar(
                                          child: Icon(Icons.person),
                                        ),
                                        title: Text(post.comments[index].toString(), style: TextStyle(color: Colors.white)),
                                      );
                                    },
                                  ),
                                ),
                                TextField(
                                  style: TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: 'Add a comment...',
                                    hintStyle: TextStyle(color: Colors.white54),
                                    suffixIcon: IconButton(
                                      icon: Icon(Icons.send, color: Colors.white),
                                      onPressed: () {
                                        final comment = postController.commentController.text;
                                        if (comment.isNotEmpty) {
                                          postController.addComment(post.id, comment);
                                          postController.commentController.clear();
                                          Get.back();
                                        }
                                      },
                                    ),
                                  ),
                                  controller: postController.commentController,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}