import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/connectify/stories_data/check_controller.dart';
import 'package:fuodz/connectify/stories_data/story_comment_screen.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:share/share.dart';


class CheckStory extends StatelessWidget {
  final int userId; // The current user ID to fetch the stories
  CheckStory({required this.userId});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CheckController>(
      init: CheckController()..fetchStoreStory(userId),
      builder: (controller) {
        if (controller.isLoading) {
          return Scaffold(
            backgroundColor: PaintColor.bgColor,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (controller.stories.isEmpty) {
          return Scaffold(
            backgroundColor: PaintColor.bgColor,
            body: Center(child: Text('No data available')),
          );
        }

        return Scaffold(
          backgroundColor: PaintColor.bgColor,
          body: ListView.builder(
            itemCount: controller.stories.length,
            itemBuilder: (context, index) {
              var story = controller.stories[index];
              var isPostLiked = controller.likedPosts[story.id] ?? false;

              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: CutCard(
                  painter: CustomLawyerCard(),
                  child: Card(
                    color: PaintColor.tranColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ListTile(
                        //   title:
                          Text(
                            story.title ?? 'No Title',
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyLarge!.color,
                            ),
                          ),
                        // ),
                        Container(
                          height: 250,
                          width: 300,
                          child: Image.network(
                            '${Api.webURL}/assets/uploads/stories_posts/${story.image}',
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Text('Total Likes: ${story.totalLike ?? 0}',
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: Theme.of(context).textTheme.bodyLarge!.color)),
                              IconButton(
                                icon: Icon(
                                  isPostLiked
                                      ? Icons.thumb_up
                                      : Icons.thumb_up_alt_outlined,
                                  color: isPostLiked ? Colors.red : AppColor.shimmerBaseColor,
                                ),
                                onPressed: () {
                                  controller.likeOrDislikeStory(story.id!);
                                },
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.comment,
                                  color: AppColor.shimmerBaseColor,
                                ),
                                onPressed: () {
                                  Get.to(() => StoryCommentsScreen(
                                    postId: story.id!,
                                    postTitle: story.title!,
                                    postImage:
                                    '${Api.webURL}/assets/uploads/stories_posts/' +
                                        story.image!,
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
                                    'Check out this reel: ${Api.webURL}/assets/uploads/reals_posts/${story.image}',
                                    subject: story.title ?? 'Check out this reel!',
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
          ),
        );
      },
    );
  }
}
