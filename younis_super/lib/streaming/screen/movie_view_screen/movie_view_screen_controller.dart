import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:fuodz/streaming/controller/base_controller.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/model/content/fetch_saved_content.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen.dart';
import 'package:fuodz/streaming/screen/series_view_screen/series_view_screen_controller.dart';
import 'package:fuodz/streaming/services/api_service.dart';
import 'package:fuodz/streaming/utils/const_res.dart';
import 'package:fuodz/streaming/utils/extension.dart';
import 'package:fuodz/streaming/utils/url_res.dart';




class MovieViewScreenController extends BaseController {
  List<Content> moreLikeContents = [];
  bool isApiCall = false;
  bool hasMoreData = true;

  Content movieData;
  ScrollController scrollController = ScrollController();

  MovieViewScreenController(this.movieData);

  @override
  void onReady() {
    // getInterstitialAdAds();
    fetchMoreLikeContent();
    fetchScrollData();
    super.onReady();
  }

  void fetchMoreLikeContent() {
    isApiCall = true;
    if (!hasMoreData) {
      return;
    }
    ApiService().callPost(
      completion: (response) {
        List<String> dataIds = [];
        isApiCall = false;
        FetchSavedContent result = FetchSavedContent.fromJson(response);
        if (result.status == true) {
          List<String> list =
              moreLikeContents.map((e) => e.id?.toString() ?? '').toList();
          result.data?.forEach((element) {
            if (!list.contains(element.id?.toString())) {
              moreLikeContents.add(element);
            }
          });
          update();
        }
        result.data?.forEach((element) {
          dataIds.add('${element.id}');
        });

        if ((result.data?.length ?? 0) < cLimit) {
          hasMoreData = false;
        }
      },
      param: {
        uContentType: '${movieData.contentType}',
        uContentId: '${movieData.id}',
        uStart: moreLikeContents.length,
        uLimit: '$cLimit'
      },
      url: UrlRes.fetchMoreLikeContent,
    );
  }

  void fetchScrollData() {
    scrollController.addListener(() {
      if (scrollController.offset >=
          scrollController.position.maxScrollExtent) {
        if (!isApiCall) {
          fetchMoreLikeContent();
        }
      }
    });
  }

  void onSavedBtnClick(int p1) {
    update();
  }

  onMovieCardTap(Content p1) {
    if (p1.contentType == 1) {
      Get.delete<MovieViewScreenController>().then((value) {
        Get.to(() => MovieViewScreen(data: p1), preventDuplicates: false);
      });
    } else {
      Get.delete<SeriesViewScreenController>().then((value) {
        Get.to(() => SeriesViewScreen(data: p1), preventDuplicates: false);
      });
    }
  }

  void onShareBtnClick(Content p1) {
    HapticFeedback.mediumImpact();
    BranchUniversalObject buo = BranchUniversalObject(
      canonicalIdentifier: 'flutter/branch',
      title: p1.title ?? '',
      imageUrl: (p1.poster ?? '').baseUrl,
      contentDescription: p1.description ?? '',
      publiclyIndex: true,
      locallyIndex: true,
    );
    BranchLinkProperties lp = BranchLinkProperties();
    String dataResponse = jsonEncode(p1.toJson());
    lp.addControlParam(uContentId, dataResponse);
    // if (GetPlatform.isIOS) {
    //   if (buo.imageUrl != '') {
    //     FlutterBranchSdk.showShareSheet(
    //         buo: buo, linkProperties: lp, messageText: '');
    //   } else {
    //     rootBundle.load(AssetRes.iosAppIcon).then((data) {
    //       FlutterBranchSdk.shareWithLPLinkMetadata(
    //           buo: buo,
    //           linkProperties: lp,
    //           icon: data.buffer.asUint8List(),
    //           title: p1.description ?? '');
    //     });
    //   }
    // } else {
    FlutterBranchSdk.getShortUrl(buo: buo, linkProperties: lp).then((value) {
      Share.share(value.result ?? '', subject: p1.title ?? '');
    });
    // }
  }
}
