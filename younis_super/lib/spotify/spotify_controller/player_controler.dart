


import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../model/successmodel.dart';
import '../webservice/apiservices.dart';

class PlayerController extends GetxController {
  var successModel = SuccessModel().obs;
  var videoViewSuccessModel = SuccessModel().obs;
  var addContentToPlayModel = SuccessModel().obs;

  var loading = false.obs;
  var currentSubtitle = ''.obs;
  var currentQuality = ''.obs;

  void setCurrentSubtitle(String subtitleName) {
    currentSubtitle.value = subtitleName;
  }

  void setCurrentQuality(String qualityName) {
    currentQuality.value = qualityName;
  }

  Future<void> getAddContentPlay(
    String contentType,
    String episodeID,
    String audioBookType,
    String contentID,
  ) async {
    loading.value = true;
    addContentToPlayModel.value = await ApiService().addToPlay(
      contentType,
      episodeID,
      audioBookType,
      contentID,
    );
    loading.value = false;
  }

  Future<void> addVideoView(String videoId, String videoType, String otherId) async {
    debugPrint("addVideoView videoId :====> $videoId");
    debugPrint("addVideoView otherId :====> $otherId");
    debugPrint("addVideoView videoType :==> $videoType");
    
    loading.value = true;
    videoViewSuccessModel.value = await ApiService().videoView(videoId, videoType, otherId);
    debugPrint("addVideoView message :==> ${videoViewSuccessModel.value.message}");
    
    loading.value = false;
  }

  Future<void> addToContinue(
      String contentId, String contentType, String stopTime, String contentEpisodeId, String audiobookType) async {
    debugPrint("addToContinue stopTime :==> $stopTime");
    debugPrint("addToContinue contentId :==> $contentId");
    debugPrint("addToContinue contentType :==> $contentType");
    debugPrint("addToContinue contentEpisodeId :==> $contentEpisodeId");
    debugPrint("addToContinue audiobookType :==> $audiobookType");
    
    loading.value = true;
    successModel.value = await ApiService().addContinueWatching(
        contentId, contentType, stopTime, contentEpisodeId, audiobookType);
    debugPrint("addToContinue message :==> ${successModel.value.message}");
    
    loading.value = false;
  }

  Future<void> removeFromContinue(
      String contentId, String contentType, String contentEpisodeId, String audiobookType) async {
    loading.value = true;
    successModel.value = await ApiService().removeContinueWatching(
        contentId, contentType, contentEpisodeId, audiobookType);
    debugPrint("remove_continue_watching message :==> ${successModel.value.message}");
    
    loading.value = false;
  }

  void clearController() {
    debugPrint("<================ clearController ================>");
    successModel.value = SuccessModel();
    videoViewSuccessModel.value = SuccessModel();
    currentSubtitle.value = '';
    loading.value = false;
  }
}
