import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/Youtube/plain_title.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Youtube/controller/youtube_video_controller.dart';
import 'package:fuodz/Youtube/screens/youtube_player_screen.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart'; 



class YoutubeDashboardScreen extends StatefulWidget {
      const YoutubeDashboardScreen(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  State<YoutubeDashboardScreen> createState() => _YoutubeDashboardScreenState();
}

class _YoutubeDashboardScreenState extends State<YoutubeDashboardScreen> {
  final YoutubeVideoController videoController = Get.put(YoutubeVideoController());

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
         backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
          title: Text('Dashboard',style: TextStyle(color: PaintColor.textColor),),
          bottom: TabBar(
        tabs: [
          Tab(text: 'All Videos'),
          Tab(text: 'Trending'),
          Tab(text: 'Shorts'),
        ],
        labelColor: PaintColor.textColor,      
        indicatorSize: TabBarIndicatorSize.tab,      
        unselectedLabelColor: PaintColor.unselectedAppbarTextColor,     
        indicator: BoxDecoration(
          color: PaintColor.bgColor,                    
          borderRadius: BorderRadius.zero,   
        ),
      ), 
        ),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(8.0),
              child: CustomPaint(
                painter: CustomSuperForm(),
                child: TextField(
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Search videos...',
                    hintStyle: TextStyle(color: PaintColor.textColor),
                    prefixIcon: Icon(Icons.search,color: PaintColor.textColor),
                    
                  ),
                  onSubmitted: (query) {
                    videoController.fetchVideos(query);
                  },
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  VideoList(videoController: videoController),
                  VideoList(videoController: videoController),
                  VideoList(videoController: videoController),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VideoList extends StatelessWidget {
  final YoutubeVideoController videoController;

  VideoList({required this.videoController});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (videoController.isLoading.value) {
        return Center(child: CircularProgressIndicator());
      }

      if (videoController.videos.isEmpty) {
        return Center(child: Text('No videos found',style: TextStyle(color: PaintColor.textColor),));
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
            child: CutCard(
              painter: RectangleCard(),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListTile(
                  leading:CutCard(
                  painter: HomeCard(),
                    child: Image.network(
                      thumbnailUrl,
                      width: 100,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(title,style: TextStyle(color: PaintColor.textColor),),
                  onTap: () {
                    Get.to(() => VideoPlayerScreen(videoId: videoId));
                  },
                ),
              ),
            ),
          );
        },
      );
    });
  }
}
