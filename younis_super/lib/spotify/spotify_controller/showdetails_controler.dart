

import 'package:flutter/material.dart';
import 'package:fuodz/spotify/model/commentmodel.dart' as review;
import 'package:get/get.dart';

import '../../social/model/comment_model.dart';
import '../model/contentdetailmodel.dart';
import '../model/episodebycontentmodel.dart';
import '../model/episodebyseasonmodel.dart';
import '../model/sectiondetailmodel.dart';
import '../model/successmodel.dart';
import '../utils/utils.dart';
import '../webservice/apiservices.dart';

class ShowDetailsController extends GetxController {
  // Models
  SuccessModel successModel = SuccessModel();
  SuccessModel episodeBuyModel = SuccessModel();
  SuccessModel addcontenttoplayModel = SuccessModel();
  SectionDetailModel sectionDetailModel = SectionDetailModel();
  EpisodeBySeasonModel episodeBySeasonModel = EpisodeBySeasonModel();
  ContentDetailsModel contentdetailsModel = ContentDetailsModel();
  EpisodeByContentModel videobycontentmodel = EpisodeByContentModel();
  EpisodeByContentModel audiobycontentmodel = EpisodeByContentModel();

  CommentModel getReviewModel = CommentModel();
  SuccessModel addreviewModel = SuccessModel();
  SuccessModel editreviewModel = SuccessModel();
  SuccessModel deletereviewModel = SuccessModel();
  var reviewList = <review.Result>[].obs;

  // Loading states
  var loading = false.obs;
  var detailsLoading = false;
  var reviewloading = false.obs;
  var seasonPos = 0.obs;
  var mCurrentEpiPos = 0.obs;
  var tabClickedOn = "episodes".obs;
  var tabNovelClickedOn = "chapters".obs;
  var totalRows, totalPage, currentPage;
  var loadmore = false.obs;
  var isMorePage = false.obs;
  var commentText = ''.obs;

  // Set loading states
  void setLoading(bool isLoading) {
    loading.value = isLoading;
    detailsLoading = isLoading;
    reviewloading.value = isLoading;
  }

  // Fetch content details
  Future<void> getContentDetails(contentId, contentType) async {
    debugPrint("API Calling");
    detailsLoading = true;
    contentdetailsModel =
        await ApiService().contentDetails(contentId, contentType);
    detailsLoading = false;
  }

  // Fetch episode buy information
  Future<void> getEpisodeBuy(
      contentType, episodeID, audioBookType, contentID, coin) async {
    loading.value = true;
    episodeBuyModel = await ApiService()
        .buyEpisode(contentType, episodeID, audioBookType, contentID, coin);
    debugPrint("API Calling == ${episodeBuyModel.toJson()}");
    loading.value = false;
  }

  // Fetch content to play
  Future<void> getAddContentPlay(
      contentType, episodeID, audioBookType, contentID) async {
    loading.value = true;
    addcontenttoplayModel = await ApiService()
        .addToPlay(contentType, episodeID, audioBookType, contentID);
    loading.value = false;
  }

  // Fetch video by content
  Future<void> getVideoByContent(contentId, pageno) async {
    loading.value = true;
    videobycontentmodel =
        await ApiService().episodeVideoByContent(contentId, pageno);
    debugPrint("videobycontentmodel  ${videobycontentmodel.toJson()}");
    loading.value = false;
  }

  // Fetch audio by content
  Future<void> getAudioByContent(contentId, pageno) async {
    loading.value = true;
    audiobycontentmodel =
        await ApiService().episodeAudioByContent(contentId, pageno);
    debugPrint("audiobycontentmodel  ${audiobycontentmodel.toJson()}");
    loading.value = false;
  }

  // Set load more
  void setLoadMore(bool loadmoreFlag) {
    loadmore.value = loadmoreFlag;
  }

  // Fetch reviews
  Future<void> getReviews(contentId, contentType, pageNo) async {
    reviewloading.value = true;
    getReviewModel =
        await ApiService().getreviews(contentId, contentType, pageNo);
    setaudioPaginationData(getReviewModel.totalRows, getReviewModel.totalPage,
        getReviewModel.currentPage, getReviewModel.morePage);

    if (getReviewModel.result != null &&
        (getReviewModel.result?.length ?? 0) > 0) {
      reviewList.addAll(getReviewModel.result!.map((item) => item));
      final Map<int, review.Result> postMap = {
        for (var item in reviewList) (item.id ?? 0): item
      };
      reviewList.assignAll(postMap.values.toList());
      setLoadMore(false);
    }

    debugPrint("getReviewModel == ${getReviewModel.status}");
    debugPrint("getReviewModel == ${getReviewModel.message}");
    reviewloading.value = false;
  }

  // Set audio pagination data
  void setaudioPaginationData(
      int? totalRows, int? totalPage, int? currentPage, bool? isMorePage) {
    this.currentPage = currentPage;
    this.totalRows = totalRows;
    this.totalPage = totalPage;
    isMorePage = isMorePage ?? false;
  }

  // Add reviews
  Future<void> getAddReviews(contentID, comment, contenttype, rating) async {
    loading.value = true;
    addreviewModel =
        await ApiService().addreviews(contentID, comment, contenttype, rating);
    debugPrint("addreviewModel == ${addreviewModel.toJson()}");
    loading.value = false;
  }

  // Edit reviews
  Future<void> getEditReviews(contentID, comment, rating) async {
    loading.value = true;
    editreviewModel =
        await ApiService().editreviews(contentID, comment, rating);
    debugPrint("editreviewModel == ${editreviewModel.toJson()}");
    loading.value = false;
  }

  // Delete reviews
  Future<void> getDeleteReviews(contentID) async {
    loading.value = true;
    deletereviewModel = await ApiService().deletereviews(contentID);
    debugPrint("deletereviewModel == ${deletereviewModel.toJson()}");
    loading.value = false;
  }

  // Fetch section details
  Future<void> getSectionDetails(
      typeId, videoType, videoId, upcomingType) async {
    loading.value = true;
    sectionDetailModel = await ApiService()
        .sectionDetails(typeId, videoType, videoId, upcomingType);
    loading.value = false;
  }

  // Set episode by season
  void setEpisodeBySeason(episodeModel) async {
    episodeBySeasonModel = episodeModel;
    debugPrint(
        "setEpisodeBySeason episodeBySeasonModel ================> ${episodeBySeasonModel.result?.length}");
     getLastWatchedEpisode();
  }

  // Get last watched episode
  void getLastWatchedEpisode() {
    for (var i = 0; i < (episodeBySeasonModel.result?.length ?? 0); i++) {
      if ((episodeBySeasonModel.result?[i].stopTime ?? 0) > 0) {
        if (episodeBySeasonModel.result?[i].videoDuration != null) {
          if ((episodeBySeasonModel.result?[i].videoDuration ?? 0) > 0 &&
              (episodeBySeasonModel.result?[i].videoDuration ?? 0) !=
                  (episodeBySeasonModel.result?[i].stopTime ?? 0) &&
              (episodeBySeasonModel.result?[i].videoDuration ?? 0) >
                  (episodeBySeasonModel.result?[i].stopTime ?? 0)) {
            mCurrentEpiPos.value = i;
            return;
          } else {
            mCurrentEpiPos.value = 0;
          }
        }
      }
    }
    if ((episodeBySeasonModel.result?.length ?? 0) > 0 &&
        mCurrentEpiPos.value == -1) {
      mCurrentEpiPos.value = 0;
    }
    debugPrint("mCurrentEpiPos ========> ${mCurrentEpiPos.value}");
  }

  // Set bookmark
  Future<void> setBookMark(BuildContext context, contentType, contentId) async {
    loading.value = true;
    if ((contentdetailsModel.result?[0].isBookMark ?? 0) == 0) {
      contentdetailsModel.result?[0].isBookMark = 1;
      Utils.showSnackbar(context, "success", "addwatchlistmessage", true);
    } else {
      contentdetailsModel.result?[0].isBookMark = 0;
      Utils.showSnackbar(context, "success", "removewatchlistmessage", true);
    }
    loading.value = false;
    getAddBookMark(contentType, contentId);
  }

  // Add or remove bookmark
  Future<void> getAddBookMark(contentType, contentId) async {
    debugPrint("getAddBookMark videoType :==> $contentType");
    debugPrint("getAddBookMark videoId :==> $contentId");
    successModel = await ApiService().addRemoveBookmark(contentType, contentId);
    debugPrint("add_remove_bookmark status :==> ${successModel.status}");
    debugPrint("add_remove_bookmark message :==> ${successModel.message}");
  }

  // Set season position
  Future<void> setSeasonPosition(int position) async {
    debugPrint("setSeasonPosition ===> $position");
    mCurrentEpiPos.value = -1;
     getLastWatchedEpisode();
    seasonPos.value = position;
  }

  // Update rent purchase
  void updateRentPurchase() {
    if (sectionDetailModel.result != null) {
      sectionDetailModel.result?.rentBuy == 1;
    }
  }

  // Update premium purchase
  void updatePremiumPurchase() {
    if (sectionDetailModel.result != null) {
      sectionDetailModel.result?.premiumBuy == 1;
    }
  }

  setTabClick(String s) {}
}
