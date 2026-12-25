import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/connectify/models/social_post.dart';
import 'package:fuodz/connectify/view/posts/comments_screen.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:share/share.dart';
import '../controllers/get_social_post_controller.dart'; 

class ConnectifyDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    PostData selectedPost = PostData();

    return Scaffold(
        backgroundColor: PaintColor.bgColor,
        body: GetBuilder<GetSocialPostController>(builder: (controller) {
          if (controller.isLoading) {
            return Center(
              child: CircularProgressIndicator(),
            );
          } else if (controller.allPosts.isEmpty) {
            return Center(
              child: Text(
                'No posts available',
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium!.color),
              ),
            );
          } else {
            return ListView.builder(
              itemCount: controller.allPosts.length,
              itemBuilder: (context, index) {
                var allPost = controller.allPosts[index];
                var isPostLiked = controller.likedPosts[allPost.id] ??
                    false; // Check liked status for this post

                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CutCard(
                    painter: CustomLawyerCard(),
                    child: Card(
                      color: PaintColor.tranColor,
                      child: Column(
                        // crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ListTile(
                          //   title:
                            Text(
                              allPost.title ?? 'No Title',
                              style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .color),
                            ),
                          // ),
                          Container(
                            height: 250,
                            width: 400,
                            child: Image.network(
                              '${Api.webURL}/assets/uploads/social_posts/' +
                                  '${allPost.image}',
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceEvenly,
                              children: [
                                Text('Total Likes: ${allPost.totalLike ?? 0}',
                                    style: TextStyle(
                                        fontSize: 14,
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .color)),
                                IconButton(
                                  icon: Icon(
                                    isPostLiked
                                        ? Icons.thumb_up
                                        : Icons
                                            .thumb_up_alt_outlined, // Update icon based on liked status
                                    color: isPostLiked
                                        ? Colors.red
                                        : AppColor.shimmerBaseColor,
                                  ),
                                  onPressed: () {
                                    controller.likeOrDislikePost(allPost.id!);
                                  },
                                ),

                                IconButton(
                                  icon: Icon(
                                    Icons.comment,
                                    color: AppColor.shimmerBaseColor,
                                  ),
                                  onPressed: () {
                                    Get.to(() => CommentsScreen(
                                          postId: allPost.id!,
                                          postTitle: allPost.title!,
                                          postImage:
                                              '${Api.webURL}/assets/uploads/social_posts/' +
                                                  allPost.image!,
                                        ));
                                  },
                                ),


                                IconButton(
                                  icon: Icon(
                                    Icons.share,
                                    color: AppColor.primaryColor,
                                  ),
                                  onPressed: () {
                                    Share.share(
                                      'Check out this reel: ${Api.webURL}/assets/uploads/reals_posts/${allPost.image}',
                                      subject: allPost.title ?? 'Check out this reel!',
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }
        }));
  }
}
