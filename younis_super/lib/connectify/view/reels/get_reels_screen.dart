import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fuodz/connectify/controllers/get_social_post_controller.dart'; 
import 'package:fuodz/connectify/view/reels/create_reels_screen.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/square_card.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/constants/api.dart'; 

 
class GetReelsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {  

    return Scaffold(
       floatingActionButton: FloatingActionButton(heroTag: null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        onPressed: () {
          Get.to(() => StoreReelView ());
        },
        child: Icon(Icons.add),
        backgroundColor: PaintColor.bgColor,
      ),
      backgroundColor: AppColor.shimmerBaseColor,
      appBar: AppBar(
       backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Reel Overview',
          style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
        ),
      ),
      body:  
          GetBuilder<GetSocialPostController>(builder: (controller) {
            if (controller.isLoading) {
              return Center(
                child: CircularProgressIndicator(),
              );
            } else if (controller.reels.isEmpty) {
              return Container(
                color: PaintColor.bgColor,
                child: Center(
                  child: TextButton(
                    onPressed: () {
                      controller.storeReel('title', 'image');
                    },
                    child: Text(
                      'No reels available',
                      style: TextStyle(color: Theme.of(context).textTheme. bodyLarge!.color),
                    ),
                  ),
                ),
              );
            } else {
              return ListView.builder(
                itemCount: controller.reels.length,
                itemBuilder: (context, index) {
                  final item = controller.reels[index];
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CutCard(
                      painter: SquareCard(), 
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Card(
                          color: Colors.transparent,
                          margin: EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListTile(
                                title: Text(
                                  item.title ?? '',
                                  style: TextStyle(color: AppColor.shimmerBaseColor),
                                ),
                              ),
                              if (item.image != null)
                                Image.network(
                                  '${Api.webURL}/assets/uploads/reals_posts/' +
                                      '${item.image!}',
                                ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit,
                                        color: AppColor.shimmerBaseColor,
                                      ),
                                      onPressed: () {
                                        // Add functionality for editing the reel
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.delete,
                                          color: AppColor.shimmerBaseColor),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: Text('Delete Reel'),
                                            actions: [
                                              TextButton(
                                                child: Text('No'),
                                                onPressed: () =>
                                                    Navigator.of(context).pop(),
                                              ),
                                              TextButton(
                                                child: Text('Yes'),
                                                onPressed: () async {
                                                  // Navigator.of(context).pop();
                                                  final title = controller.titleController.text;
                                                  File? image = controller.image;
                                                  final postId = item.id!;
                                                  if (image != null) {
                                                    controller.deletePost(
                                                        item.id!, title, image.path);
                                                  } else {
                                                    controller.deletePost(
                                                        item.id!, title, '');
                                                  }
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
                                          color: AppColor.shimmerBaseColor),
                                      onPressed: () {
                                        Get.to(() => StoreReelView ());
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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
