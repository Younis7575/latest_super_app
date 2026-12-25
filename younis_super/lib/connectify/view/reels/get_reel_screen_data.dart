
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/connectify/controllers/get_reel_data_controller.dart';
import 'package:fuodz/connectify/view/reels/reel_comment_screen.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:share/share.dart';

class ReelView extends StatelessWidget {
  final ReelController controller = Get.put(ReelController());

  ReelView({Key? key}) : super(key: key) {
    controller.fetchReels();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body: Obx(() {
        if (controller.neReel.isEmpty) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: controller.neReel.length,
          itemBuilder: (context, index) {
            var allReel = controller.neReel[index];
            var isPostLiked = controller.likedPosts[allReel.id] ?? false; // Corrected default value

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
                          allReel.title ?? 'No Title',
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .color),
                        ),
                      // ),

                      Container(
                        height: 250,
                        width: 300,
                        child: Image.network(
                          '${Api.webURL}/assets/uploads/reals_posts/' +
                              '${allReel.image}',
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text('Total Likes: ${allReel.totalLike ?? 0}',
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
                                    : Icons.thumb_up_alt_outlined, // Update icon based on liked status
                                color: isPostLiked
                                    ? Colors.red
                                    : AppColor.shimmerBaseColor,
                              ),
                              onPressed: () {
                                controller.likeOrDislikeReel(allReel.id!);
                              },
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.comment,
                                color: AppColor.shimmerBaseColor,
                              ),
                              onPressed: () {
                                Get.to(() => ReelCommentsScreen(
                                  postId: allReel.id!,
                                  postTitle: allReel.title!,
                                  postImage:
                                  '${Api.webURL}/assets/uploads/reals_posts/' +
                                      allReel.image!,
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
                                  'Check out this reel: ${Api.webURL}/assets/uploads/reals_posts/${allReel.image}',
                                  subject: allReel.title ?? 'Check out this reel!',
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
      }),
    );
  }
}

