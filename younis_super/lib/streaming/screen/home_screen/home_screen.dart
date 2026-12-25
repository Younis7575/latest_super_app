import 'package:flutter/material.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/screen/home_screen/home_screen_controller.dart';
import 'package:fuodz/streaming/screen/home_screen/widget/home_categories.dart';
import 'package:fuodz/streaming/screen/home_screen/widget/home_page_view.dart';
import 'package:fuodz/streaming/screen/home_screen/widget/home_shimmer.dart';
import 'package:fuodz/streaming/screen/home_screen/widget/home_top_bar.dart';
import 'package:fuodz/streaming/screen/home_screen/widget/home_top_pick.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body: GetBuilder<VideoHomeScreenController>(
        init: VideoHomeScreenController(),
        builder: (controller) {
          return  
              SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const HomeTopBar(),
                    Expanded(
                      child: SingleChildScrollView(
                        child: controller.isLoading
                            ? const HomeShimmer()
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  HomePageView(
                                    controller: controller,
                                    currentPage: controller.currentPage,
                                    featured: controller.featured,
                                    onCardClick: controller.onCardClick,
                                    onPageChange: controller.onPageChange,
                                  ),
                                  const SizedBox(height: 10),
                                  HomeCategories(category: controller.category),
                                  const SizedBox(height: 6),
                                  HomeTopPick(
                                    topPickup: controller.topPickup,
                                    onCardClick: controller.onCardClick,
                                  )
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              );
           
        },
      ),
    );
  }
}
