import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:get/get.dart';

import '../../../constants/ui_data/ui_color.dart';
import '../controllers/store_story_comment_controller.dart';

class StoryCommentsScreen extends StatefulWidget {
  final int postId;
  final String postTitle;
  final String postImage;

  StoryCommentsScreen(
      {required this.postId, required this.postTitle, required this.postImage});

  @override
  State<StoryCommentsScreen> createState() => _StoryCommentsScreenState();
}

class _StoryCommentsScreenState extends State<StoryCommentsScreen> {
  final StoryCommentController controller = Get.put(StoryCommentController());

  final commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller.fetchStoryComments(widget.postId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text('Story Comments',style: TextStyle( color: PaintColor.textColor,),),
      ),
      body:
      Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 250),
            child: Text(widget.postTitle,style: TextStyle( color: PaintColor.textColor,fontSize: 20)),
          ),
          SizedBox(height: 20,),
          Container(
            height: 300,
            width: 300,
            child: widget.postImage.isNotEmpty
                ? Image.network(widget.postImage)
                : null,
          ),

          Expanded(
            child: Obx(() {
              if (controller.isLoading) {
                return Center(child: CircularProgressIndicator());
              } else if (controller.comments.isEmpty) {
                return Center(child: Text('No comments available',style: TextStyle( color: PaintColor.textColor,),));
              } else {
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      Text('Total Comments: ${controller.comments.length}'),
                      Expanded(
                        child: ListView.builder(
                          itemCount: controller.comments.length,
                          itemBuilder: (context, index) {
                            final comment = controller.comments[index];
                            return ListTile(
                              title: Text(comment['comment'] ?? ''),
                              subtitle: Text('User ID: ${comment['user_id']}'),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }
            }),
          ),
          Padding(

            padding: const EdgeInsets.all(8.0),
            child: CustomOutline(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: commentController,
                      decoration: InputDecoration(
                          hintText: 'Enter your comment',
                          hintStyle:TextStyle( color: PaintColor.textColor,),
                          border: InputBorder.none
                      ),

                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.send,color: PaintColor.iconColor2,),
                    onPressed: () async {
                      await controller.StoreStoryComment(
                          widget.postId, commentController.text);
                      commentController.clear();
                      // await controller.fetchComments(widget.postId);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

    );
  }
}
