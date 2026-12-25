import 'package:flutter/material.dart';
import 'package:fuodz/streaming/model/content/fetch_category.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/controller/base_controller.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/streaming/utils/url_res.dart';

class CategoryScreenController extends BaseController {
  List<Category> categories = [];
  bool hasMore = true;
  bool isApiCall = false;
  ScrollController scrollController = ScrollController();

  @override
  void onReady() {
    getCategory();
    fetchScrollData();
    super.onReady();
  }

  void getCategory() {
    isApiCall = true;
    if (!hasMore) {
      return;
    }
    if (categories.isEmpty) {
      startLoading();
    }
    ApiService().callPost(
      completion: (response) {
        isApiCall = false;
        stopLoading();
        FetchCategory result = FetchCategory.fromJson(response);
        if (result.status == true) {
          categories.addAll(result.data ?? []);
          update();
        } else {
          showSnackBar(result.message.toString());
        }
        if ((result.data?.length ?? 0) < cLimit) {
          hasMore = false;
        }
      },
      param: {uStart: categories.length, uLimit: '$cLimit'},
      url: UrlRes.fetchCategoryList,
    );
  }

  void fetchScrollData() {
    scrollController.addListener(() {
      if (scrollController.offset >=
          scrollController.position.maxScrollExtent) {
        if (!isApiCall) {
          getCategory();
        }
      }
    });
  }
}
