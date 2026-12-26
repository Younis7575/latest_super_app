import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/connectify/controllers/get_reel_data_controller.dart';
import 'package:fuodz/connectify/view/reels/Update_reel_screen.dart';
import 'package:fuodz/connectify/view/reels/create_reels_screen.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/social/helper/imports/reel_imports.dart';
import 'package:get/get.dart';

class ReelOverViewScreen extends StatelessWidget {
  final ReelController controller = Get.put(ReelController());

  ReelOverViewScreen({Key? key}) : super(key: key) {
    controller.fetchReels();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Reels Overview',
          style: TextStyle(
            color: PaintColor.textColor,
          ),
        ),
      ),
      // floatingActionButton: FloatingActionButton(heroTag: null,
      //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      //   onPressed: () {
      //     Get.to(() => StoreReelView());
      //   },
      //   child: Icon(Icons.add),
      //   backgroundColor: PaintColor.bgColor,
      // ),
      floatingActionButton: FloatingActionButton(heroTag: null,
        onPressed: () {
          Get.to(() => StoreReelView());
        },
        child: Icon(Icons.add),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),

      body: Obx(() {
        if (controller.neReel.isEmpty) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: controller.neReel.length,
          itemBuilder: (context, index) {
            var allReel = controller.neReel[index];
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: CutCard(
                    painter: CustomLawyerCard(),
                child: Card(
                 color: PaintColor.tranColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Text(
                          allReel.title ?? 'No Title',
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .color),
                        ),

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
                                Icons.edit,
                                color: Colors.green,
                              ),
                              onPressed: () {
                                Get.to(() => UpdateReelView(
                                  storyId: allReel.id!,
                                  currentTitle: allReel.title,
                                  currentImageUrl: '${Api.webURL}/assets/uploads/reals_posts/${allReel.image}',
                                ));
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.zero),
                                    title: Text(
                                      'Delete Reel',
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .color),
                                    ),
                                    actions: [
                                      TextButton(
                                        child: Text(
                                          'No',
                                          style: TextStyle(
                                              color: AppColor.primaryColor),
                                        ),
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                      ),
                                      TextButton(
                                        child: Text(
                                          'Yes',
                                          style: TextStyle(
                                              color: AppColor.primaryColor),
                                        ),
                                        onPressed: ()
                                            // async
                                            {
                                          //   // Navigator.of(context).pop();
                                          //   final title =
                                          //       controller.titleController.text;
                                          //   File? image = controller.image;
                                          //   final postId = item.id!;
                                          //   // await controller.deletePost(postId, title,image);
                                          //
                                          //   // Get.back();
                                          //   if (image != null) {
                                          //     controller.deletePost(
                                          //         item.id!, title, image.path);
                                          //   } else {
                                          //     controller.deletePost(
                                          //         item.id!, title, '');
                                          //   }
                                          //   // controller.updatePost();
                                          //   Get.back();
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.create_new_folder_rounded,
                                  color: AppColor.primaryColor),
                              onPressed: () {
                                Get.to(() => CreateReelScreen());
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
