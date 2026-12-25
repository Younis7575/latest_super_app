import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/model/content/fetch_content_by_category.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/category_selected_screen/widget/category_description_sheet.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen_controller.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen_controller.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/controller/base_controller.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/streaming/utils/url_res.dart';

class CategorySelectedScreenController extends BaseController {
  List<Content> contentByCategory = [];
  ScrollController scrollController = ScrollController();

  int categoryId;
  bool isApiCall = false;
  bool hasMoreData = true;

  CategorySelectedScreenController(this.categoryId);

  @override
  void onReady() {
    getContentByCategory();
    fetchScrollData();
    super.onReady();
  }

  void getContentByCategory() async {
    isApiCall = true;
    // No More Data
    if (!hasMoreData) {
      return;
    }
    if (contentByCategory.isEmpty) {
      startLoading();
    }

    ApiService().callPost(
      completion: (response) {
        isApiCall = false;
        stopLoading();
        FetchContentByCategory result =
            FetchContentByCategory.fromJson(response);
        if (result.status == true) {
          contentByCategory.addAll(result.data ?? []);
          update();
        }
        if ((result.data?.length ?? 0) < cLimit) {
          hasMoreData = false;
        }
      },
      param: {
        uCategoryId: '$categoryId',
        uStart: contentByCategory.length,
        uLimit: '$cLimit'
      },
      url: UrlRes.fetchContentByCategory,
    );
  }

  void fetchScrollData() {
    scrollController.addListener(() {
      if (scrollController.offset >=
          scrollController.position.maxScrollExtent) {
        if (!isApiCall) {
          getContentByCategory();
        }
      }
    });
  }

  void onEyeClick({String? title, String? description}) {
    Get.bottomSheet(
      CategoryDescriptionSheet(title: title, description: description),
      isScrollControlled: true,
    );
  }

  onMovieCardClick(Content p1) {
    if (p1.contentType == 1) {
      Get.delete<MovieViewScreenController>().then((value) {
        Get.to(() => MovieViewScreen(data: p1), preventDuplicates: false);
      });
    } else {
      Get.delete<SeriesViewScreenController>().then((value) {
        Get.to(() => SeriesViewScreen(data: p1));
      });
    }
  }
}
