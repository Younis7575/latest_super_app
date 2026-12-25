import 'package:flutter/material.dart';
import '../../../constants/ui_data/ui_color.dart';
import '../../stories_data/check_view.dart';
import '../connectify_home.dart';
import '../reels/get_reel_screen_data.dart';

class NewsFeedScreen extends StatelessWidget {
  Future<int> fetchCurrentUserId() async {
    await Future.delayed(Duration(seconds: 2));
    return 123;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: fetchCurrentUserId(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
              backgroundColor: PaintColor.bgColor,
              appBar: AppBar(
                  backgroundColor: PaintColor.appBarColor,
                  title: Text(
                    'Feed',
                    style:
                    TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                  )),
            body: Center(child: CircularProgressIndicator(backgroundColor: PaintColor.bgColor,)));
        } else if (snapshot.hasError) {
          return Scaffold(
              appBar: AppBar(
                  backgroundColor: PaintColor.appBarColor,
                  title: Text(
                    'Feed',
                    style:
                    TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                  )),
              body: Center(child: Text('Error: ${snapshot.error}')));
        } else if (snapshot.hasData) {
          int currentUserId = snapshot.data ?? 0; // Get the user ID from the snapshot
          return DefaultTabController(
            length: 3,
            child: Scaffold(
              appBar: AppBar(
                backgroundColor: PaintColor.appBarColor,
                title: Text(
                  'Feed',
                  style:
                  TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                ),
                bottom: TabBar(
                  tabs: [
                    Tab(text: 'Post'),
                    Tab(text: 'Reels'),
                    Tab(text: 'Stories'),
                  ],
                  indicator: BoxDecoration(
                    color:  PaintColor.appBarColor,
                    border: Border(
                      bottom: BorderSide(
                        color: PaintColor.NeonSelect,
                        width: 1.0,
                      ),
                    ),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                ),
              ),
              body: TabBarView(
                children: [
                  ConnectifyDashboard(),
                  ReelView(),
                  CheckStory(userId: currentUserId), // Pass the user ID to the stories screen
                ],
              ),
            ),
          );
        } else {
          // Handle case where snapshot doesn't contain data
          return Center(child: Text('No data available'));
        }
      },
    );
  }
}



