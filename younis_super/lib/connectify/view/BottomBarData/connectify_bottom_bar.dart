import 'package:flutter/material.dart';
import 'package:fuodz/connectify/stories_data/check_view.dart';
import 'package:fuodz/connectify/controllers/connectify_bottom_bar_controller.dart';
import 'package:fuodz/connectify/controllers/dashboardController.dart';
import 'package:fuodz/connectify/controllers/get_social_post_controller.dart';
import 'package:fuodz/connectify/view/BottomBarData/story_overview.dart';
import 'package:fuodz/connectify/view/connectify_home.dart';
import 'package:fuodz/connectify/view/BottomBarData/post_overview.dart';
import 'package:fuodz/connectify/view/reels/get_reel_screen_data.dart'; 
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/auth.service.dart'; 
import 'package:get/get.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';

import '../feed/home_feed_screen.dart';
import 'Reels_overview.dart';



class ConnectifyBottomBarView extends StatelessWidget {
  final ConnectifyBottomBarController controller = Get.put(ConnectifyBottomBarController());
  final SocialDashboardController socialDashboardController = Get.put(SocialDashboardController());
  final GetSocialPostController postController = Get.put(GetSocialPostController());

  // Future to fetch user ID dynamically from AuthService
  Future<int> fetchUserId() async {
    var user = await AuthServices.getCurrentUser();  // Assuming this method fetches current user
    return user.id;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: fetchUserId(),  // Fetch user ID when the widget is built
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),  // Show loading indicator while fetching user ID
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text("Error fetching user data")),  // Handle error state
          );
        }

        int currentUserId = snapshot.data ?? 0;  // Fallback to 0 if no user ID is available

        return Scaffold(
          backgroundColor: PaintColor.appBarColor,
          body: Obx(() {
            return IndexedStack(
              index: controller.selectedIndex.value,
              children: [
                NewsFeedScreen(),
                ConnectifyEditDelete(),
                ReelOverViewScreen(),
                StoriesOverview(userId: currentUserId),
              ],
            );
          }),
          bottomNavigationBar: Obx(
            () => BottomNavigationBar(
              currentIndex: controller.selectedIndex.value,
              onTap: controller.onItemTapped,
              selectedItemColor: AppColor.primaryColor,
              unselectedItemColor: AppColor.primaryColor,
              items: [
                BottomNavigationBarItem(
                  backgroundColor: PaintColor.appBarColor,
                  icon: Image.asset(gifpath.home2, height: 30, width: 25, color: Colors.white),
                  label: 'Feed',
                ),
                BottomNavigationBarItem(
                  backgroundColor: PaintColor.appBarColor,
                  icon: Image.asset(gifpath.post, height: 30, width: 25, color: Colors.white),
                  label: 'Post',
                ),
                BottomNavigationBarItem(
                  backgroundColor: PaintColor.appBarColor,
                  icon: Image.asset(gifpath.video, height: 30, width: 25, color: Colors.white),
                  label: 'Reels',
                ),
                BottomNavigationBarItem(
                  backgroundColor: PaintColor.appBarColor,
                  icon: Image.asset(gifpath.chat, height: 30, width: 25, color: Colors.white),
                  label: 'Story',
                ), 
              ],
            ),
          ),
        );
      },
    );
  }
}
