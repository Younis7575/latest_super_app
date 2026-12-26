import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/Youtube/plain_title.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/podcast/podcast_controller.dart';
import 'package:get/get.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:fuodz/live_television/screens/tv_player_screen.dart';
import 'package:fuodz/client/models/vendor_type.dart';

// class PodcastDashboardScreen extends StatelessWidget {
class PodcastDashboardScreen extends StatefulWidget {
  const PodcastDashboardScreen(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  State<PodcastDashboardScreen> createState() => _PodcastDashboardScreenState();
}

class _PodcastDashboardScreenState extends State<PodcastDashboardScreen> {
  final PodcastVideoController podcastController = Get.put(PodcastVideoController());
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Podcasts',
          style: TextStyle(color: PaintColor.textColor),
        ),
      ),
      body: Column(
        children: [
          // Horizontal List of Podcast Categories
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: podcastController.podcastCategories.length,
              itemBuilder: (context, index) {
                final category = podcastController.podcastCategories[index];
                return GestureDetector(
                  onTap: () {
                    // Fetch videos for the selected category
                    podcastController.fetchPodcastVideos(Safe.str(category['query']));
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: PaintColor.appBarColor,
                          child: Icon(
                            Icons.mic, // Use a microphone icon for podcasts
                            color: PaintColor.textColor,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          Safe.str(category['name']),
                          style: TextStyle(
                            color: PaintColor.textColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // List of Podcast Videos
          Expanded(
            child: Obx(() {
              if (podcastController.isLoading.value) {
                return Center(child: CircularProgressIndicator());
              }

              if (podcastController.podcastVideos.isEmpty) {
                return Center(
                  child: Text(
                    'No podcast videos found',
                    style: TextStyle(color: PaintColor.textColor),
                  ),
                );
              }

              return ListView.builder(
                itemCount: podcastController.podcastVideos.length,
                itemBuilder: (context, index) {
                  final video = podcastController.podcastVideos[index];
                  final videoId = video['id']['videoId'];
                  final title = plainTitle(video['snippet']['title']);
                  final thumbnailUrl = video['snippet']['thumbnails']['medium']['url'];

                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                      onTap: () {
                        // Navigate to the video player screen
                        Get.to(() => TVVideoPlayerScreen(videoId: videoId));
                      },
                      child: Row(
                        children: [
                          ClipPath(clipper: const CutCardClipper(cut: 9), child: Image.network(
                              thumbnailUrl,
                              width: 120,
                              height: 80,
                              fit: BoxFit.cover,
                            )),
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
          ),
        ],
      ),
    );
  }
}