import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fuodz/connectify/view/posts/create_post_screen.dart';
import 'package:fuodz/connectify/view/posts/update_post_screen.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:get/get.dart';
import 'package:fuodz/constants/api.dart';
import '../../controllers/get_social_post_controller.dart';

class ConnectifyEditDelete extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      floatingActionButton: FloatingActionButton(heroTag: null,
        onPressed: () {
          Get.to(() => CreatePostScreen());
        },
        child: Icon(Icons.add),
       
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      // backgroundColor: AppColor.shimmerBaseColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Post Overview',
          style:
              TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
        ),
      ),
      body: GetBuilder<GetSocialPostController>(builder: (controller) {
        if (controller.isLoading) {
          return Center(
            child: CircularProgressIndicator(),
          );
        } else if (controller.posts.isEmpty) {
          return TextButton(
            onPressed: () {
              controller.storePost('title', 'image');
            },
            child: Text(
              'No posts available',
              style: TextStyle(color:  Theme.of(context).textTheme.bodyLarge!.color,),
            ),
          );
        } else {
          return ListView.builder(
            itemCount: controller.posts.length,
            itemBuilder: (context, index) {
              final item = controller.posts[index];
              return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CutCard(
                    painter: CustomLawyerCard(),
                      child: Card(
                        color: PaintColor.tranColor,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Container(
                            //   child:
                              Text(
                                item.title ?? '',
                                style: TextStyle(color: PaintColor.textColor),
                              ),
                            // ),
                            if (item.image != null)
                              Container(
                                height: 250,
                                width: 300,
                                child: Image.network(
                                  '${Api.webURL}/assets/uploads/social_posts/' +
                                      '${item.image!}',
                                ),
                              ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      Icons.edit,
                                      color: Colors.green,
                                    ),
                                    onPressed: () {
                                      Get.to(() => UpdatePostScreen(
                                            id: item.id.toString(),
                                            title: item.title ?? '',
                                            imageUrl: item.image != null
                                                ? '${Api.webURL}/assets/uploads/social_posts/${item.image!}'
                                                : null,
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
                                          title: Text('Delete Post',style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),),
                                          actions: [
                                            TextButton(
                                              child: Text('No',style: TextStyle(color: AppColor.primaryColor),),
                                              onPressed: () =>
                                                  Navigator.of(context).pop(),
                                            ),
                                            TextButton(
                                              child: Text('Yes',style: TextStyle(color: AppColor.primaryColor),),
                                              onPressed: () async {
                                                // Navigator.of(context).pop();
                                                final title =
                                                    controller.titleController.text;
                                                File? image = controller.image;
                                                final postId = item.id!;
                                                // await controller.deletePost(postId, title,image);

                                                // Get.back();
                                                if (image != null) {
                                                  controller.deletePost(
                                                      item.id!, title, image.path);
                                                } else {
                                                  controller.deletePost(
                                                      item.id!, title, '');
                                                }
                                                // controller.updatePost();
                                                Get.back();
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
                                      Get.to(() => CreatePostScreen());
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
      }),
    );
  }
}
