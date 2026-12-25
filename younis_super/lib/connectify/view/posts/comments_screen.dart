import 'package:flutter/material.dart';
import 'package:fuodz/connectify/controllers/get_social_post_controller.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:get/get.dart';
import '../../../constants/ui_data/ui_color.dart';
import '../../../fundraising/backend/utils/custom_snackbar.dart';
import '../../controllers/get_post_comment_controller.dart';






class CommentsScreen extends StatefulWidget {
  final int postId;
  final String postTitle;
  final String postImage;

  CommentsScreen({
    required this.postId,
    required this.postTitle,
    required this.postImage,
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final GetSocialPostController controller = Get.put(GetSocialPostController());
  final GetPostCommentController _getPostCommentController = Get.put(GetPostCommentController());
  final TextEditingController commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller.fetchComments(widget.postId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Comments',
          style: TextStyle(color: PaintColor.textColor),
        ),
      ),
      body: SingleChildScrollView( // Make the entire body scrollable
        child: Column(
          children: [
            // Display Post Title
            Padding(
              padding: const EdgeInsets.only(right: 250),
              child: Text(
                widget.postTitle,
                style: TextStyle(color: PaintColor.textColor, fontSize: 20),
              ),
            ),
            // Display Post Image if available
            widget.postImage.isNotEmpty
                ? Image.network(widget.postImage)
                : SizedBox.shrink(),

            Obx(() {
              if (_getPostCommentController.comments.isEmpty) {
                return Center(
                  child: Text(
                    'No comments available',
                    style: TextStyle(color: PaintColor.textColor),
                  ),
                );
              } else {
                return ListView.builder(
                  itemCount: _getPostCommentController.comments.length,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final comment = _getPostCommentController.comments[index];

                    // Ensure the comment matches the postId
                    if (comment.postId == widget.postId) {
                      return ListTile(
                        title: Text(comment.comment ?? ''),
                        subtitle: Text('User ID: ${comment.userId}'),
                      );
                    } else {
                      return SizedBox.shrink(); // Skip comments that don't match the postId
                    }
                  },
                );
              }
            }),

            // Comment Input Field and Send Button
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: CustomOutline(
                child: Row(
                  children: [
                    // Comment TextField
                    Expanded(
                      child: TextField(
                        controller: commentController,
                        decoration: InputDecoration(
                          hintText: 'Enter your comment',
                          hintStyle: TextStyle(color: PaintColor.textColor),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    // Send Button
                    IconButton(
                      icon: Icon(Icons.send, color: PaintColor.iconColor2),
                      onPressed: () async {
                        if (commentController.text.isNotEmpty) {
                          await controller.storeComment(
                              widget.postId, commentController.text);
                          commentController.clear();
                          controller.fetchComments(widget.postId); // Refresh comments
                        } else {
                          CustomSnackBar.error('Please enter a comment');
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
