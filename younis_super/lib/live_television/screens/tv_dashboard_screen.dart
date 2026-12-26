
// import 'package:flutter/material.dart';
// import 'package:fuodz/client/models/vendor_type.dart';
// import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
// import 'package:fuodz/constants/ui_data/home_card.dart';
// import 'package:fuodz/constants/ui_data/rectangle_card.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';
// import 'package:fuodz/live_television/controller/tv_video_controller.dart';
// import 'package:fuodz/live_television/screens/tv_player_screen.dart';
// import 'package:get/get.dart';

// class TVDashboardScreen extends StatefulWidget {
//   const TVDashboardScreen(this.vendorType, {Key? key}) : super(key: key);

//   final VendorType vendorType;
//   @override
//   State<TVDashboardScreen> createState() => _TVDashboardScreenState();
// }

// class _TVDashboardScreenState extends State<TVDashboardScreen> {
//   final TVVideoController videoController = Get.put(TVVideoController());
//   final List<Map<String, dynamic>> categories = [
//     {'name': 'Dramas', 'icon': Icons.theaters},
//     {'name': 'Movies', 'icon': Icons.movie},
//     {'name': 'Shows', 'icon': Icons.live_tv},
//     {'name': 'News', 'icon': Icons.article},
//     {'name': 'Sports', 'icon': Icons.sports},
//     {'name': 'Music', 'icon': Icons.music_note},
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: PaintColor.bgColor,
//       appBar: AppBar(
//         backgroundColor: PaintColor.appBarColor,
//         title: Text(
//           'Live Television',
//           style: TextStyle(color: PaintColor.textColor),
//         ),
//       ),
//       body: Column(
//         children: [
//           // Search Bar
//           Padding(
//             padding: EdgeInsets.all(8.0),
//             child: CustomPaint(
//               painter: CustomSuperForm(),
//               child: TextField(
//                 decoration: InputDecoration(
//                   border: InputBorder.none,
//                   hintText: 'Search videos...',
//                   hintStyle: TextStyle(color: PaintColor.textColor),
//                   prefixIcon: Icon(Icons.search, color: PaintColor.textColor),
//                 ),
//                 onSubmitted: (query) {
//                   videoController.fetchVideos(query);
//                 },
//               ),
//             ),
//           ),

//           // Horizontal List of Categories
//           SizedBox(
//             height: 100,
//             child: ListView.builder(
//               scrollDirection: Axis.horizontal,
//               itemCount: categories.length,
//               itemBuilder: (context, index) {
//                 final category = categories[index];
//                 return Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: Column(
//                     children: [
//                       CircleAvatar(
//                         radius: 30,
//                         backgroundColor: PaintColor.appBarColor,
//                         child: Icon(
//                           category['icon'],
//                           color: PaintColor.textColor,
//                         ),
//                       ),
//                       SizedBox(height: 5),
//                       Text(
//                         category['name'],
//                         style: TextStyle(
//                           color: PaintColor.textColor,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),

//           // Vertical List of Videos by Category
//           Expanded(
//             child: ListView.builder(
//               itemCount: categories.length,
//               itemBuilder: (context, index) {
//                 final category = categories[index];
//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: Text(
//                         category['name'],
//                         style: TextStyle(
//                           color: PaintColor.textColor,
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     SizedBox(
//                       height: 200,
//                       child: Obx(() {
//                         if (videoController.isLoading.value) {
//                           return Center(child: CircularProgressIndicator());
//                         }

//                         if (videoController.videos.isEmpty) {
//                           return Center(
//                             child: Text(
//                               'No videos found',
//                               style: TextStyle(color: PaintColor.textColor),
//                             ),
//                           );
//                         }

//                         return ListView.builder(
//                           scrollDirection: Axis.horizontal,
//                           itemCount: videoController.videos.length,
//                           itemBuilder: (context, index) {
//                             final video = videoController.videos[index];
//                             final videoId = video['id']['videoId'];
//                             final title = plainTitle(video['snippet']['title']);
//                             final thumbnailUrl =
//                                 video['snippet']['thumbnails']['medium']['url'];

//                             return Padding(
//                               padding: const EdgeInsets.all(8.0),
//                               child: GestureDetector(
//                                 onTap: () {
//                                   Get.to(() => TVVideoPlayerScreen(videoId: videoId));
//                                 },
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     ClipRRect(
//                                       borderRadius: BorderRadius.circular(10),
//                                       child: Image.network(
//                                         thumbnailUrl,
//                                         width: 150,
//                                         height: 100,
//                                         fit: BoxFit.cover,
//                                       ),
//                                     ),
//                                     SizedBox(height: 5),
//                                     SizedBox(
//                                       width: 150,
//                                       child: Text(
//                                         title,
//                                         style: TextStyle(
//                                           color: PaintColor.textColor,
//                                           fontSize: 14,
//                                         ),
//                                         maxLines: 2,
//                                         overflow: TextOverflow.ellipsis,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         );
//                       }),
//                     ),
//                   ],
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/Youtube/plain_title.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/live_television/controller/tv_video_controller.dart';
import 'package:fuodz/live_television/screens/tv_category_screen.dart';
import 'package:fuodz/live_television/screens/tv_player_screen.dart'; 
import 'package:get/get.dart';
 
class TVDashboardScreen extends StatefulWidget {
  const TVDashboardScreen(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  State<TVDashboardScreen> createState() => _TVDashboardScreenState();
}

class _TVDashboardScreenState extends State<TVDashboardScreen> {
  final TVVideoController videoController = Get.put(TVVideoController());
  final List<Map<String, dynamic>> categories = [
    {'name': 'Dramas', 'icon': Icons.theaters},
    {'name': 'Movies', 'icon': Icons.movie},
    {'name': 'Shows', 'icon': Icons.live_tv},
    {'name': 'News', 'icon': Icons.article},
    {'name': 'Sports', 'icon': Icons.sports},
    {'name': 'Music', 'icon': Icons.music_note},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Live Television',
          style: TextStyle(color: PaintColor.textColor),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: EdgeInsets.all(8.0),
            child: CustomPaint(
              painter: CustomSuperForm(),
              child: TextField(
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search videos...',
                  hintStyle: TextStyle(color: PaintColor.textColor),
                  prefixIcon: Icon(Icons.search, color: PaintColor.textColor),
                ),
                onSubmitted: (query) {
                  videoController.fetchVideos(query);
                },
              ),
            ),
          ),

          // Horizontal List of Categories
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return GestureDetector(
                  onTap: () {
                    // Navigate to the CategoryVideosScreen with the selected category
                    Get.to(() => CategoryVideosScreen(categoryName: Safe.str(category['name'])));
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: PaintColor.appBarColor,
                          child: Icon(
                            category['icon'],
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

          // Display Featured Videos (Optional)
          Expanded(
            child: Obx(() {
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