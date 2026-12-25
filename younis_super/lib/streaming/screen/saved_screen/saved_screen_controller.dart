
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/model/content/fetch_saved_content.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/controller/base_controller.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/streaming/utils/url_res.dart';

class SavedScreenController extends BaseController {
  List<Content> savedList = [];
  bool hasMoreData = true;
  bool isApiCall = false;
  ScrollController scrollController = ScrollController();

  @override
  void onReady() {
    getSavedContent();
    fetchScrollData();
    super.onReady();
  }

  void getSavedContent() async {
    var user = await AuthServices.getCurrentUser();
    isApiCall = true;
    // No More Data
    if (!hasMoreData) {
      return;
    }

    if (savedList.isEmpty) {
      isLoading = true;
    }
    ApiService().callPost(
      completion: (response) {
        FetchSavedContent result = FetchSavedContent.fromJson(response);
        if (result.status == true) {
          savedList.addAll(result.data ?? []);
          update();
        } else {
          showSnackBar(result.message.toString());
        }
        isApiCall = false;
        isLoading = false;
        if ((result.data?.length ?? 0) < cLimit) {
          hasMoreData = false;
        }
      },
      url: UrlRes.fetchSavedContent,
      param: {
        uUserId: user.id.toString(),
        uStart: savedList.length,
        uLimit: '$cLimit',
      },
    );
  }

  void fetchScrollData() {
    scrollController.addListener(() {
      if (scrollController.offset >=
          scrollController.position.maxScrollExtent) {
        if (!isApiCall) {
          getSavedContent();
        }
      }
    });
  }

  onBookmarkClick({required Content content}) async {
    HapticFeedback.mediumImpact();

    int index = savedList.indexWhere((e) => e.id == content.id);
    if (index > -1) {
      savedList.remove(content);
      update();
    } else {
      savedList.add(content);

      update();
    }

    var user = await AuthServices.getCurrentUser();
    ApiService().callPost(
        completion: (response) async {},
        param: {
          "user_id": '${user.id}',
          'type': "movie",
          "item_id": '${content.id}',
        },
        url: UrlRes.updateSavedContent);
  }

  onSavedCardClick(Content p1) {
    if (p1.contentType == 1) {
      Get.to(() => MovieViewScreen(data: p1))?.then((value) {
        update();
      });
    } else {
      Get.to(() => SeriesViewScreen(data: p1))?.then((value) {
        update();
      });
    }
  }
}
