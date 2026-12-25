
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/raddit/radit_controller.dart';
import 'package:fuodz/raddit/radit_post_widget.dart';
import 'package:get/get.dart';
import 'package:fuodz/client/models/vendor_type.dart';

class RaditDashboardScreen extends StatefulWidget {
  const RaditDashboardScreen(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  State<RaditDashboardScreen> createState() => _RaditDashboardScreenState();
}

class _RaditDashboardScreenState extends State<RaditDashboardScreen> {
  final RaditPostController postController = Get.put(RaditPostController());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Add listener for infinite scrolling
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        postController.loadMorePosts();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Raddit',
          style: TextStyle(color: PaintColor.textColor),
        ),
      ),
      body: Obx(() {
        if (postController.isLoading.value && postController.posts.isEmpty) {
          return Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: () async {
            await postController.fetchPosts(refresh: true);
          },
          child: ListView.builder(
            controller: _scrollController,
            itemCount: postController.posts.length + 1, // +1 for loading indicator
            itemBuilder: (context, index) {
              if (index < postController.posts.length) {
                return RaditPostWidget(post: postController.posts[index]);
              } else {
                return postController.isFetchingMore.value
                    ? Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : SizedBox.shrink(); // Hide if no more posts
              }
            },
          ),
        );
      }),
    );
  }
}