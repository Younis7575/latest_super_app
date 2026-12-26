import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/connectify/stories_data/check_controller.dart';
import 'package:fuodz/connectify/view/storie/post_story.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';

import '../../stories_data/update_story_screen.dart';

class StoriesOverview extends StatelessWidget {
  final int userId;  // The current user ID to fetch the stories
  StoriesOverview({required this.userId});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CheckController>(
      init: CheckController()..fetchStoreStory(userId), // Fetch data when view is initialized
      builder: (controller) {
        if (controller.isLoading) {
          return Scaffold(
            backgroundColor: PaintColor.bgColor,
            appBar: AppBar(
              backgroundColor: PaintColor.appBarColor,
              title: Text('Stories Overview',style: TextStyle(color: PaintColor.textColor),),
            ),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (controller.storeStoryModel == null || controller.storeStoryModel!.data == null) {
          return Scaffold(
            backgroundColor: PaintColor.bgColor,
            appBar: AppBar(
            backgroundColor: PaintColor.appBarColor,
            title: Text('Stories Overview',style: TextStyle(color: PaintColor.textColor),),
          ),
            body: Center(child: Text('No data available')),
          );
        }

        return Scaffold(
          backgroundColor: PaintColor.bgColor,
          appBar: AppBar(
            backgroundColor: PaintColor.appBarColor,
            title: Text('Stories Overview',style: TextStyle(color: PaintColor.textColor),),
          ),
          // floatingActionButton: FloatingActionButton(heroTag: null,
          //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          //   onPressed: () {
          //     Get.to(() => StoreStoryView());
          //   },
          //   child: Icon(Icons.add),
          //   backgroundColor: PaintColor.bgColor,
          // ),
          floatingActionButton: FloatingActionButton(heroTag: null,
            onPressed: () {
              Get.to(() => StoreStoryView());
            },
            child: Icon(Icons.add),

            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          ),
          body: ListView.builder(
            itemCount: controller.storeStoryModel!.data!.length,
            itemBuilder: (context, index) {
              var story = controller.storeStoryModel!.data![index];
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
                          Text(story.title ?? 'No Title',style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),),
                        // ),
                        Container(
                          height: 250,
                          width: 300,
                          child: Image.network(
                            '${Api.webURL}/assets/uploads/stories_posts/' +
                                '${story.image}',
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceEvenly,
                            children: [
                              Text(
                                  'Total Likes: ${story.totalLike ?? 0}',
                                  style: TextStyle(fontSize: 14,color: Theme.of(context).textTheme.bodyLarge!.color)
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.edit,
                                  color: Colors.green,
                                ),
                                onPressed: () {
                                  Get.to(() => UpdateStoryView(
                                    storyId: story.id!,
                                    currentTitle: story.title,
                                    currentImageUrl: '${Api.webURL}/assets/uploads/stories_posts/${story.image}',
                                  ));
                                },
                              ),
                              IconButton(
                                icon: Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                                      title: Text('Delete Reel',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),),
                                      actions: [
                                        TextButton(
                                          child: Text('No',style: TextStyle(color: AppColor.primaryColor),),
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                        ),
                                        TextButton(
                                          child: Text('Yes',style: TextStyle(color: AppColor.primaryColor),),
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
                                  Get.to(() => StoreStoryView());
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
