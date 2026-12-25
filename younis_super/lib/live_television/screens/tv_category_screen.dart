import 'package:fuodz/Youtube/plain_title.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/live_television/controller/tv_video_controller.dart';
import 'package:fuodz/live_television/screens/tv_player_screen.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class CategoryVideosScreen extends StatelessWidget {
  final String categoryName;

  const CategoryVideosScreen({Key? key, required this.categoryName}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TVVideoController videoController = Get.put(
        TVVideoController(categoryName),
        tag: 'tv $categoryName',
        permanent: true);

    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          categoryName,
          style: TextStyle(color: PaintColor.textColor),
        ),
      ),
      body: Obx(() {
        if (videoController.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (videoController.videos.isEmpty) {
          return Center(
            child: Text(
              'No videos found',
              style: TextStyle(color: PaintColor.textColor),
            ),
          );
        }

        return ListView.builder(
          itemCount: videoController.videos.length,
          itemBuilder: (context, index) {
            final video = videoController.videos[index];
            final videoId = video['id']['videoId'];
            final title = plainTitle(video['snippet']['title']);
            final thumbnailUrl = video['snippet']['thumbnails']['medium']['url'];

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: GestureDetector(
                onTap: () {
                  Get.to(() => TVVideoPlayerScreen(videoId: videoId));
                },
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        thumbnailUrl,
                        width: 120,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: PaintColor.textColor,
                          fontSize: 16,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}