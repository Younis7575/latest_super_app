

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../model/videobyidmodel.dart';
import '../utils/constant.dart';
import '../webservice/apiservices.dart'; 
import 'package:fuodz/spotify/model/videobyidmodel.dart' as content;
import 'package:fuodz/spotify/model/videobyidmodel.dart' as language;

class VideoByIDController extends GetxController {
  var videoByIdModel = VideoByIdModel().obs; // Observable
  var loading = false.obs; // Observable for loading state

  // Load more related variables
  var isLoading = false.obs;
  var loadMore = false.obs;

  // Content data variables
  int? totalRows, totalPage, currentPage;
  bool? isMorePage;
  var contentDataList = <content.Result>[].obs; // Observable list for content data
  var videoDataList = <language.Result>[].obs; // Observable list for video data

  void setLoading(bool isLoading) {
    loading.value = isLoading;
  }

  void setContentDataPaginationData(int? totalRows, int? totalPage, int? currentPage, bool? isMorePage) {
    this.currentPage = currentPage;
    this.totalRows = totalRows;
    this.totalPage = totalPage;
    this.isMorePage = isMorePage;
  }

  Future<void> getVideoByCategory(String categoryID, String typeId, int pageNo) async {
    debugPrint("getVideoByCategory userID :======> ${Constant.userID}");
    debugPrint("getVideoByCategory categoryID :==> $categoryID");
    debugPrint("getVideoByCategory typeId :======> $typeId");
    
    loading.value = true;
    videoByIdModel.value = await ApiService().videoByCategory(categoryID, typeId, pageNo);

    if (videoByIdModel.value.status == 200) {
      setContentDataPaginationData(
          videoByIdModel.value.totalRows,
          videoByIdModel.value.totalPage,
          videoByIdModel.value.currentPage,
          videoByIdModel.value.morePage
      );

      if (videoByIdModel.value.result != null && (videoByIdModel.value.result?.length ?? 0) > 0) {
        for (var i = 0; i < (videoByIdModel.value.result?.length ?? 0); i++) {
          videoDataList.add(videoByIdModel.value.result![i]);
        }
        final Map<int, language.Result> postMap = {};
        videoDataList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        videoDataList.value = postMap.values.toList(); // Update observable list
        setLoadMore(false);
      }
    }

    loading.value = false;
  }

  Future<void> getVideoByLanguage(String languageID, String typeId, int pageNo) async {
    loading.value = true;
    videoByIdModel.value = await ApiService().videoByLanguage(languageID, typeId, pageNo);
    
    if (videoByIdModel.value.status == 200) {
      setContentDataPaginationData(
          videoByIdModel.value.totalRows,
          videoByIdModel.value.totalPage,
          videoByIdModel.value.currentPage,
          videoByIdModel.value.morePage
      );

      if (videoByIdModel.value.result != null && (videoByIdModel.value.result?.length ?? 0) > 0) {
        for (var i = 0; i < (videoByIdModel.value.result?.length ?? 0); i++) {
          videoDataList.add(videoByIdModel.value.result![i]);
        }
        final Map<int, language.Result> postMap = {};
        videoDataList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        videoDataList.value = postMap.values.toList(); // Update observable list
        setLoadMore(false);
      }
    }

    loading.value = false;
  }

  void clearVideoByIDController() {
    debugPrint("<================ clearVideoByIDProvider ================>");
    videoByIdModel.value = VideoByIdModel();
    videoDataList.clear(); // Clear the observable list
    currentPage = 0;
    totalPage = 0;
  }

  void setLoadMore(bool loadMore) {
    this.loadMore.value = loadMore;
  }
}
