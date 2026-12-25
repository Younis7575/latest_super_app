
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../social/model/comment_model.dart';
import '../model/artistprofilemodel.dart';
import '../model/contentdetailmodel.dart';
import '../model/episodebycontentmodel.dart';
import '../model/novelsectionlistmodel.dart';
import '../model/sectionbannermodel.dart';
import '../model/successmodel.dart';
import 'package:fuodz/spotify/model/episodebycontentmodel.dart' as novel;
import 'package:fuodz/spotify/model/novelsectionlistmodel.dart' as sectiondata;
import '../utils/utils.dart';
import '../webservice/apiservices.dart';
import 'package:fuodz/spotify/model/commentmodel.dart' as review;

class NovelSectionController extends GetxController {
  var novelsectionListModel = NovelSectionListModel().obs;
  var contentdetailsModel = ContentDetailsModel().obs;
  var novelchaptermodel = EpisodeByContentModel().obs;
  var getReviewModel = CommentModel().obs;
  var addremovefollowModel = SuccessModel().obs;
  var sectionBannerModel = SectionBannerModel().obs;
  var addreviewModel = SuccessModel().obs;
  var editreviewModel = SuccessModel().obs;
  var deletereviewModel = SuccessModel().obs;
  var artistProfileModel = ArtistProfileModel().obs;
  var successModel = SuccessModel().obs;
  var episodeBuyModel = SuccessModel().obs;
  var addcontenttoplayModel = SuccessModel().obs;
  var sectionListData = <sectiondata.Result>[].obs;

  var loadingBanner = false.obs;
  var loadingSection = false.obs;
  var loading = false.obs;
  var reviewloading = false.obs;

  var seasonPos = 0.obs;
  var mCurrentEpiPos = (-1).obs;
  var cBannerIndex = 0.obs;
  var lastTabPosition = 0.obs;

  var tabNovelClickedOn = "chapters".obs;

  var totalrows = 0.obs;
  var totalPage = 0.obs;
  var currentPage = 0.obs;
  var isMorePage = false.obs;

  var novelList = <novel.Result>[].obs;
  var noveltotalRows = 0.obs;
  var noveltotalPage = 0.obs;
  var novelcurrentPage = 0.obs;
  var novelisMorePage = false.obs;

  var reviewList = <review.Result>[].obs;
  var loadmore = false.obs;
  var doComment = false.obs;

  var reviewtotalrows = 0.obs;
  var reviewtotalPage = 0.obs;
  var reviewcurrentPage = 0.obs;
  var reviewisMorePage = false.obs;

  // Method to set loading flags
  // void setLoading(bool flagLoading) {
  //   loading.value = flagLoading;
  //   loadingSection.value = flagLoading;
  //   reviewloading.value = flagLoading;
  //   loadingBanner.value = flagLoading;
  // }

  Future<void> addToContinue(
      contentId, contentType, stopTime, contentEpisodeId, audiobookType) async {
    debugPrint("addToContinue stopTime :==> $stopTime");
    loading.value = true;
    successModel.value = await ApiService().addContinueWatching(
        contentId, contentType, stopTime, contentEpisodeId, audiobookType);
    debugPrint("addToContinue message :==> ${successModel.value.message}");
    loading.value = false;
  }

  void checkIsBuy(bool checkIsBuy) {
    doComment.value = checkIsBuy;
    debugPrint('doComment == $doComment');
  }

  Future<void> getSectionBanner(typeId, isHomePage) async {
    debugPrint("getSectionBanner typeId :==> $typeId");
    loadingBanner.value = true;
    sectionBannerModel.value =
        await ApiService().novelsectionBanner(typeId, isHomePage);
    debugPrint("get_banner status :==> ${sectionBannerModel.value.status}");
    loadingBanner.value = false;
  }

  Future<void> getEpisodeBuy(
      contentType, episodeID, audioBookType, contentID, coin) async {
    loading.value = true;
    episodeBuyModel.value = await ApiService()
        .buyEpisode(contentType, episodeID, audioBookType, contentID, coin);
    loading.value = false;
  }

  Future<void> getAddContentPlay(
      contentType, episodeID, audioBookType, contentID) async {
    debugPrint("addcontenttoplayModel contentType == $contentType");
    loading.value = true;
    addcontenttoplayModel.value = await ApiService()
        .addToPlay(contentType, episodeID, audioBookType, contentID);
    loading.value = false;
  }

  Future<void> getNovelChapterdetails(contentId, pageno) async {
    loading.value = true;
    novelchaptermodel.value =
        await ApiService().episodeByBook(contentId, pageno);
    setaudioPaginationData(
        novelchaptermodel.value.totalRows,
        novelchaptermodel.value.totalPage,
        novelchaptermodel.value.currentPage,
        novelchaptermodel.value.morePage);
    if (novelchaptermodel.value.result != null &&
        (novelchaptermodel.value.result?.length ?? 0) > 0) {
      novelList.addAll(novelchaptermodel.value.result!);
      novelList.assignAll(novelList.toSet().toList());
      setLoadMore(false);
    }
    loading.value = false;
  }

  void setNovelTabClick(clickedOn) {
    tabNovelClickedOn.value = clickedOn;
  }

  void setTabPosition(position) {
    lastTabPosition.value = position;
  }

  Future<void> setBookMark(BuildContext context, contentType, contentId) async {
    loading.value = true;
    if ((contentdetailsModel.value.result?[0].isBookMark ?? 0) == 0) {
      contentdetailsModel.value.result?[0].isBookMark = 1;
      Utils.showSnackbar(context, "success", "addwatchlistmessage", true);
    } else {
      contentdetailsModel.value.result?[0].isBookMark = 0;
      Utils.showSnackbar(context, "success", "removewatchlistmessage", true);
    }
    loading.value = false;
    notifyChildrens();
  }

  clearProvider() {
    debugPrint("<================ clearProvider ================>");
    loadingBanner.value = false;
    loadingSection.value = false;
    sectionBannerModel.value = SectionBannerModel();
    novelsectionListModel.value = NovelSectionListModel();
    cBannerIndex.value = 0;
    lastTabPosition.value = 0;
    currentPage.value = 0;
    sectionListData;
    novelList;
    reviewList;
    tabNovelClickedOn.value = "chapters";
  }

  void setCurrentBanner(index) {
    cBannerIndex.value = index;
  }

  Future<void> getContentDetails(contentId, contentType) async {
    loading.value = true;
    contentdetailsModel.value =
        await ApiService().contentDetails(contentId, contentType);
    loading.value = false;
  }

  void setLoadMore(bool flag) {
    loadmore.value = flag;
  }

  getdeleteReviews(
    contentID,
  ) async {
    loading.value = true;
    deletereviewModel.value = await ApiService().deletereviews(
      contentID,
    );
    debugPrint("deletereviewModel == ${deletereviewModel.toJson()}");
    loading.value = false;
    update();
  }

  void setPodcastPaginationData(
      int? totalrows, int? totalPage, int? currentPage, bool? isMorePage) {
    this.currentPage.value = currentPage ?? 0;
    this.totalrows.value = totalrows ?? 0;
    this.totalPage.value = totalPage ?? 0;
    this.isMorePage.value = isMorePage ?? false;
  }

  void setaudioPaginationData(int? noveltotalRows, int? noveltotalPage,
      int? novelcurrentPage, bool? novelisMorePage) {
    this.novelcurrentPage.value = novelcurrentPage ?? 0;
    this.noveltotalRows.value = noveltotalRows ?? 0;
    this.noveltotalPage.value = noveltotalPage ?? 0;
    this.novelisMorePage.value = novelisMorePage ?? false;
  }

  Future<void> getNovelSectionList(typeId, isHomePage, pageno) async {
    loadingSection.value = true;
    novelsectionListModel.value =
        await ApiService().novelsectionList(typeId, isHomePage, pageno);
    if (novelsectionListModel.value.status == 200) {
      setPodcastPaginationData(
          novelsectionListModel.value.totalRows,
          novelsectionListModel.value.totalPage,
          novelsectionListModel.value.currentPage,
          novelsectionListModel.value.morePage);
      if (novelsectionListModel.value.result != null) {
        sectionListData.addAll(novelsectionListModel.value.result!);
        sectionListData.assignAll(sectionListData.toSet().toList());
        setLoadMore(false);
      }
    }
    loadingSection.value = false;
  }

  Future<void> getReviews(contentId, contentType, pageNo) async {
    reviewloading.value = true;
    getReviewModel.value =
        await ApiService().getreviews(contentId, contentType, pageNo);
    setReviewPAginationData(
        getReviewModel.value.totalRows,
        getReviewModel.value.totalPage,
        getReviewModel.value.currentPage,
        getReviewModel.value.morePage);
    if (getReviewModel.value.result != null) {
      reviewList.addAll(getReviewModel.value.result!);
      reviewList.assignAll(reviewList.toSet().toList());
    }
    reviewloading.value = false;
  }

  void setReviewPAginationData(
      int? totalrows, int? totalPage, int? currentPage, bool? isMorePage) {
    reviewcurrentPage.value = currentPage ?? 0;
    reviewtotalrows.value = totalrows ?? 0;
    reviewtotalPage.value = totalPage ?? 0;
    reviewisMorePage.value = isMorePage ?? false;
  }

  getAddReviews(int? id, String text, int? contentType, double d) {}
}
