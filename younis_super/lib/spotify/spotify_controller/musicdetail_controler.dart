import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/spotify/webservice/apiservices.dart';
import 'package:fuodz/spotify/model/episodebycontentmodel.dart' as podcast;

import '../model/episodebycontentmodel.dart';
import '../model/successmodel.dart';
import '../utils/dimens.dart';

class MusicDetailController extends GetxController {
  final Rx<EpisodeByContentModel> episodeByPodcastModel =
      EpisodeByContentModel().obs;
  final Rx<SuccessModel> successModel = SuccessModel().obs;
  final Rx<SuccessModel> addContentToPlayModel = SuccessModel().obs;
  Rx<SuccessModel> episodeBuyModel = SuccessModel().obs;

  RxBool loading = false.obs;
  final RxInt tabIndex = 0.obs;
  final RxBool isExpand = false.obs;
  final String isType = "episode";
  final double isHeight = Dimens.musicdetailAnimateContainerheightNormal;

  final RxList<podcast.Result> podcastEpisodeList = <podcast.Result>[].obs;
  RxInt? podcastTotalRows;
  RxInt? podcastTotalPage;
  RxInt? podcastCurrentPage;
  RxBool? podcastIsMorePage;

  RxBool loadMore = false.obs;

  get playlistcurrentPage => null;

  get playlisttotalPage => null;

  get radiototalPage => null;

  get radioisMorePage => null;

  Future<void> getEpisodeBuy(
    String contentType,
    String episodeID,
    String audioBookType,
    String contentID,
    int coin,
  ) async {
    loading.value = true;
    episodeBuyModel.value = await ApiService().buyEpisode(
      contentType,
      episodeID,
      audioBookType,
      contentID,
      coin,
    );
    debugPrint("episodeBuyModel success: ${episodeBuyModel.value.status}");
    debugPrint("episodeBuyModel message: ${episodeBuyModel.value.message}");

    loading.value = false;
  }

  Future<void> getEpisodeByPodcast(String podcastId, int pageNo) async {
    debugPrint("Api Calling for podcastId = $podcastId, pageNo = $pageNo");
    loading.value = true;
    episodeByPodcastModel.value =
        await ApiService().episodeAudioByContent(podcastId, pageNo);

    debugPrint(
        "episodeByPodcastModel = ${jsonEncode(episodeByPodcastModel.value)}");

    if (episodeByPodcastModel.value.status == 200) {
      setPodcastPaginationData(
          episodeByPodcastModel.value.totalRows,
          episodeByPodcastModel.value.totalPage,
          episodeByPodcastModel.value.currentPage,
          episodeByPodcastModel.value.morePage);

      if (episodeByPodcastModel.value.result != null &&
          (episodeByPodcastModel.value.result?.isNotEmpty ?? false)) {
        podcastEpisodeList.addAll(episodeByPodcastModel.value.result!
            .map((item) => item ?? podcast.Result()));

        final Map<int, podcast.Result> postMap = {};
        podcastEpisodeList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        podcastEpisodeList.assignAll(postMap.values.toList());
        debugPrint("Podcast EpisodeList length: ${podcastEpisodeList.length}");
        loadMore.value = false;
      }
    }
    loading.value = false;
  }

  Future<void> getSearchVideo(int pageNo) async {
    loading.value = true;
    episodeByPodcastModel.value = await ApiService().searchMusicContent(pageNo);

    debugPrint("search_video status: ${episodeByPodcastModel.value.status}");
    debugPrint("search_video message: ${episodeByPodcastModel.value.message}");

    if (episodeByPodcastModel.value.status == 200) {
      setPodcastPaginationData(
          episodeByPodcastModel.value.totalRows,
          episodeByPodcastModel.value.totalPage,
          episodeByPodcastModel.value.currentPage,
          episodeByPodcastModel.value.morePage);

      if (episodeByPodcastModel.value.result != null &&
          (episodeByPodcastModel.value.result?.isNotEmpty ?? false)) {
        podcastEpisodeList.addAll(episodeByPodcastModel.value.result!
            .map((item) => item ?? podcast.Result()));

        final Map<int, podcast.Result> postMap = {};
        podcastEpisodeList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        podcastEpisodeList.assignAll(postMap.values.toList());
        debugPrint("contentList length: ${podcastEpisodeList.length}");
        loadMore.value = false;
      }
    }
    loading.value = false;
  }

  Future<void> getEpisodeByMusic(String podcastId, int pageNo) async {
    debugPrint("Api Calling for podcastId = $podcastId");
    loading.value = true;
    episodeByPodcastModel.value =
        await ApiService().episodeMusicBySection(podcastId, pageNo);

    debugPrint(
        "episodeByPodcastModel = ${jsonEncode(episodeByPodcastModel.value)}");

    if (episodeByPodcastModel.value.status == 200) {
      setPodcastPaginationData(
          episodeByPodcastModel.value.totalRows,
          episodeByPodcastModel.value.totalPage,
          episodeByPodcastModel.value.currentPage,
          episodeByPodcastModel.value.morePage);

      if (episodeByPodcastModel.value.result != null &&
          (episodeByPodcastModel.value.result?.isNotEmpty ?? false)) {
        podcastEpisodeList.addAll(episodeByPodcastModel.value.result!
            .map((item) => item ?? podcast.Result()));

        final Map<int, podcast.Result> postMap = {};
        podcastEpisodeList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        podcastEpisodeList.assignAll(postMap.values.toList());
        debugPrint("Podcast EpisodeList length: ${podcastEpisodeList.length}");
        loadMore.value = false;
      }
    }
    loading.value = false;
  }

  Future<void> getEpisodeByAuthorMusic(String podcastId, int pageNo) async {
    debugPrint("Api Calling for podcastId = $podcastId");
    loading.value = true;
    episodeByPodcastModel.value =
        await ApiService().getMusicByArtistPlaylist(podcastId, pageNo);

    debugPrint(
        "episodeByPodcastModel = ${jsonEncode(episodeByPodcastModel.value)}");

    if (episodeByPodcastModel.value.status == 200) {
      setPodcastPaginationData(
          episodeByPodcastModel.value.totalRows,
          episodeByPodcastModel.value.totalPage,
          episodeByPodcastModel.value.currentPage,
          episodeByPodcastModel.value.morePage);

      if (episodeByPodcastModel.value.result != null &&
          (episodeByPodcastModel.value.result?.isNotEmpty ?? false)) {
        podcastEpisodeList.addAll(episodeByPodcastModel.value.result!
            .map((item) => item ?? podcast.Result()));

        final Map<int, podcast.Result> postMap = {};
        podcastEpisodeList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        podcastEpisodeList.assignAll(postMap.values.toList());
        debugPrint("Podcast EpisodeList length: ${podcastEpisodeList.length}");
        loadMore.value = false;
      }
    }
    loading.value = false;
  }

  void setPodcastPaginationData(
      int? totalRows, int? totalPage, int? currentPage, bool? isMorePage) {
    podcastTotalRows = totalRows?.obs;
    podcastTotalPage = totalPage?.obs;
    podcastCurrentPage = currentPage?.obs;
    podcastIsMorePage = isMorePage?.obs;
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

    debugPrint(
        "addContentToPlayModel result: ${addContentToPlayModel.value.result}");
    debugPrint(
        "addContentToPlayModel status: ${addContentToPlayModel.value.status}");
    debugPrint(
        "addContentToPlayModel message: ${addContentToPlayModel.value.message}");

    loading.value = false;
  }

  Future<void> addToContinue(String contentId, String contentType,
      String stopTime, String contentEpisodeId, String audiobookType) async {
    debugPrint("addToContinue stopTime: $stopTime");
    debugPrint("addToContinue contentId: $contentId");
    debugPrint("addToContinue contentType: $contentType");
    debugPrint("addToContinue contentEpisodeId: $contentEpisodeId");
    debugPrint("addToContinue audiobookType: $audiobookType");

    loading.value = true;
    successModel.value = await ApiService().addContinueWatching(
        contentId, contentType, stopTime, contentEpisodeId, audiobookType);

    debugPrint("addToContinue message: ${successModel.value.message}");
    loading.value = false;
  }

  Future<void> removeFromContinue(String contentId, String contentType,
      String contentEpisodeId, String audiobookType) async {
    loading.value = true;
    successModel.value = await ApiService().removeContinueWatching(
        contentId, contentType, contentEpisodeId, audiobookType);

    debugPrint("removeFromContinue message: ${successModel.value.message}");
    loading.value = false;
  }

  clearProvider() {
    episodeBuyModel = SuccessModel().obs;
    loading.value = false;
    // tabindex = 0;
    // isexpend = false;
    // istype = "episode";
    // isheight = Dimens.musicdetailAnimateContainerheightNormal;

    //podcastEpisodeList = [];
    // podcastEpisodeList?.clear();

    // playlistEpisodeList = [];
    // playlistEpisodeList?.clear();

    // playlisttotalPage;
    // playlistcurrentPage;
    // playlistisMorePage;

    // radioEpisodeList = [];
    // radioEpisodeList?.clear();
    // radiototalRows;
    // radiototalPage;
    // radiocurrentPage;
    // radioisMorePage;

    loadMore;
    podcastTotalRows;
    podcastTotalPage;
    podcastCurrentPage;
    podcastIsMorePage;
  }

  setLoadMore(loadmore) {
    this.loadMore.value = loadmore;
    notifyChildrens();
  }

  void changeMusicTab(String s) {}
}
