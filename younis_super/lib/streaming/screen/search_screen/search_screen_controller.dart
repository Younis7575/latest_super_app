import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/model/content/fetch_saved_content.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen_controller.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen_controller.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/controller/base_controller.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/streaming/utils/url_res.dart';

class SearchScreenController extends BaseController {
  List<Content> searchContents = [];
  bool isApiCall = false;
  bool hasMoreData = true;
  bool isFirstLoading = true;
  ScrollController scrollController = ScrollController();
  TextEditingController searchController = TextEditingController();

  @override
  void onReady() {
    fetchSearchContent();
    fetchScrollData();
    super.onReady();
  }

  void fetchSearchContent() {
    isApiCall = true;
    if (!hasMoreData) {
      return;
    }
    if (isFirstLoading) {
      startLoading();
    }

    Map<String, dynamic> map = {};
    if (searchController.text.trim().isNotEmpty) {
      map[uKeyword] = searchController.text.trim();
    }
    map[uStart] = searchContents.length;
    map[uLimit] = cLimit;

    ApiService().callPost(
      completion: (response) {
        stopLoading();
        isFirstLoading = false;
        FetchSavedContent result = FetchSavedContent.fromJson(response);
        isApiCall = false;
        if (result.status == true) {
          List<String> list =
              searchContents.map((e) => e.id?.toString() ?? '').toList();
          result.data?.forEach((element) {
            if (!list.contains(element.id?.toString())) {
              searchContents.add(element);
            }
          });
          update();
        } else {
          showSnackBar(result.message.toString());
        }
        if ((result.data?.length ?? 0) < cLimit) {
          hasMoreData = false;
        }
      },
      param: map,
      url: UrlRes.searchContent,
    );
  }

  void fetchScrollData() {
    scrollController.addListener(
      () {
        if (scrollController.offset >=
            scrollController.position.maxScrollExtent) {
          if (!isApiCall) {
            fetchSearchContent();
          }
        }
      },
    );
  }

  void onChange(String p1) {
    searchContents = [];
    hasMoreData = true;
    fetchSearchContent();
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
