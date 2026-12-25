
import 'package:flutter/material.dart';
import 'package:get/get.dart'; // Import GetX

import '../model/sectiondetailmodel.dart';
import '../model/successmodel.dart';
import '../utils/utils.dart';
import '../webservice/apiservices.dart';

class VideoDetailsController extends GetxController {
  var successModel = SuccessModel().obs; // Observable
  var sectionDetailModel = SectionDetailModel().obs; // Observable

  var loading = false.obs; 
  var tabClickedOn = "related".obs; 

  void setLoading(bool isLoading) {
    loading.value = isLoading;
  }

  Future<void> getSectionDetails(String typeId, String videoType,
      String videoId, String upcomingType) async {
    debugPrint("getSectionDetails typeId :========> $typeId");
    debugPrint("getSectionDetails videoType :=====> $videoType");
    debugPrint("getSectionDetails videoId :=======> $videoId");
    debugPrint("getSectionDetails upcomingType :==> $upcomingType");

    loading.value = true;
    sectionDetailModel.value = await ApiService()
        .sectionDetails(typeId, videoType, videoId, upcomingType);

    debugPrint("section_detail status :==> ${sectionDetailModel.value.status}");
    debugPrint(
        "section_detail message :==> ${sectionDetailModel.value.message}");

    loading.value = false;
  }

  Future<void> setBookMark(BuildContext context, String typeId,
      String videoType, String videoId) async {
    if ((sectionDetailModel.value.result?.isBookmark ?? 0) == 0) {
      sectionDetailModel.value.result?.isBookmark = 1;
      Utils.showSnackbar(context, "success", "addwatchlistmessage", true);
    } else {
      sectionDetailModel.value.result?.isBookmark = 0;
      Utils.showSnackbar(context, "success", "removewatchlistmessage", true);
    }

    getAddBookMark(typeId, videoType, videoId);
  }

  Future<void> getAddBookMark(
      String typeId, String videoType, String videoId) async {
    debugPrint("getAddBookMark typeId :==> $typeId");
    debugPrint("getAddBookMark videoType :==> $videoType");
    debugPrint("getAddBookMark videoId :==> $videoId");

    successModel.value =
        await ApiService().addRemoveBookmark(videoType, videoId);

    debugPrint("add_remove_bookmark status :==> ${successModel.value.status}");
    debugPrint(
        "add_remove_bookmark message :==> ${successModel.value.message}");
  }

  Future<void> removeFromContinue(String contentId, String contentType,
      String contentEpisodeId, String audiobookType) async {
    sectionDetailModel.value.result?.stopTime = 0;

    successModel.value = await ApiService().removeContinueWatching(
        contentId, contentType, contentEpisodeId, audiobookType);
    debugPrint("removeFromContinue message :==> ${successModel.value.message}");
  }

  void updateRentPurchase() {
    if (sectionDetailModel.value.result != null) {
      sectionDetailModel.value.result?.rentBuy = 1;
    }
  }

  void updatePrimiumPurchase() {
    if (sectionDetailModel.value.result != null) {
      sectionDetailModel.value.result?.isBuy = 1;
    }
  }

  void setTabClick(String clickedOn) {
    debugPrint("clickedOn ===> $clickedOn");
    tabClickedOn.value = clickedOn;
  }

  void clearProvider() {
    debugPrint("<================ clearProvider ================>");
    sectionDetailModel.value = SectionDetailModel();
    successModel.value = SuccessModel();
    tabClickedOn.value = "related";
  }
}
