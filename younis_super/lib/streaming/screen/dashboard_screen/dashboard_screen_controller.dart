import 'dart:convert';
import 'dart:developer';

import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/controller/base_controller.dart';
import 'package:fuodz/streaming/model/content/fetch_content_by_id.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/utils/url_res.dart';

class StreamingDashboardScreenController extends BaseController {
  int currentIndex = 0;

  void onItemSelected(int value) {
    currentIndex = value;
    update();
  }

  @override
  void onReady() {
    handleBranch();

    super.onReady();
  }

  void handleBranch() {
    // Links made with Branch need its own key; without one there is nothing to listen to.
    final Stream<Map<dynamic, dynamic>> links;
    try {
      links = FlutterBranchSdk.listSession();
    } catch (_) {
      return;
    }
    links.listen(
      (data) {
        if (data.containsKey("+clicked_branch_link") &&
            data["+clicked_branch_link"] == true) {
          var movieName = data[uContentId];
          Content topPickup = Content.fromJson(jsonDecode(movieName));
          ApiService().callPost(
              completion: (response) {
                FetchContentById result = FetchContentById.fromJson(response);
                if (result.status == true) {
                  if (result.data != null) {
                    Future.delayed(const Duration(seconds: 1)).then((value) {
                      if (result.data?.contentType == 1) {
                        Get.to(() => MovieViewScreen(data: result.data!));
                      } else {
                        Get.to(() => SeriesViewScreen(data: result.data!));
                      }
                    });
                  }
                } else {
                  showSnackBar(result.message!);
                }
              },
              url: UrlRes.fetchContentById,
              param: {
                uContentId: topPickup.id.toString(),
              });
        }
        // FlutterBranchSdk.clearPartnerParameters();
      },
      onError: (error) {
        log('Error : $error');
      },
    );
  }
}
