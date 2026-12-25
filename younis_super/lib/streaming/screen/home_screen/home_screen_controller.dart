import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/controller/base_controller.dart';
import 'package:fuodz/streaming/utils/url_res.dart';

class VideoHomeScreenController extends BaseController {
  final PageController pageController =
      PageController(viewportFraction: 0.9, initialPage: 0);
  List<Content> featured = [];
  List<Category> category = [];
  List<Content> topPickup = [];

  double currentPage = 0;
  late Timer timer;
  @override
  void onReady() {
    fetchHomePageData();
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  void fetchHomePageData() async {
    isLoading = true;

    ApiService().callPost(
      completion: (response) {
        isLoading = false;
        FetchHomePage result = FetchHomePage.fromJson(response);
        if (result.status == true) {
          featured = result.featured ?? [];
          category = result.category ?? [];
          topPickup = result.topPickup ?? [];
          _autoSliderPage(featured);
          update();
        }
      },
      url: UrlRes.fetchHomePageData,
    );
  }

  void _autoSliderPage(List<Content> featured) {
    timer = Timer.periodic(const Duration(seconds: featuredAutoSliderSecond),
        (Timer timer) {
      if (currentPage < featured.length - 1) {
        currentPage++;
      } else {
        currentPage = 0;
      }
      pageController.animateToPage(
        currentPage.toInt(),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
    pageController.addListener(() {
      currentPage = (pageController.page ?? 0).toDouble();
      update();
    });
  }

  void onCardClick(Content data) {
    if (data.contentType == 1) {
      Get.to(() => MovieViewScreen(data: data));
    } else {
      Get.to(() => SeriesViewScreen(data: data));
    }
  }

  onPageChange(int p1) {
    currentPage = p1.toDouble();
    update();
  }
}
