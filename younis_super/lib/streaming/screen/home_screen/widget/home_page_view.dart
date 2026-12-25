import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/streaming/screen/home_screen/home_screen_controller.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/home_screen/widget/home_view.dart';

class HomePageView extends StatelessWidget {
  final VideoHomeScreenController controller;
  final double currentPage;
  final List<Content> featured;

  final Function(Content) onCardClick;
  final Function(int) onPageChange;

  const HomePageView({
    super.key,
    required this.controller,
    required this.currentPage,
    required this.featured,
    required this.onCardClick,
    required this.onPageChange,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),
        AspectRatio(
          aspectRatio: 1.7,
          child: PageView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: featured.length,
            controller: controller.pageController,
            onPageChanged: onPageChange,
            itemBuilder: (context, index) {
              Content data = featured[index];
              return InkWell(
                onTap: () {
                  onCardClick(data);
                },
                child: HomeView(
                  index: index.toDouble(),
                  currentPage: currentPage.toDouble(),
                  data: data,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: SmoothPageIndicator(
            controller: controller.pageController,
            count: featured.isEmpty ? 1 : featured.length,
            effect: ExpandingDotsEffect(
              dotHeight: 6,
              dotWidth: 6,
              activeDotColor: AppColor.primaryColor,
              expansionFactor: 3.5,
              spacing: 5,
              dotColor: AppColor.shimmerBaseColor ,
            ),
            axisDirection: Axis.horizontal,
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
