import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/audiosectionlistmodel.dart';
import '../model/sectionbannermodel.dart';
import 'package:fuodz/spotify/model/sectionlistmodel.dart' as sectiondata;
import '../webservice/apiservices.dart';

class AudioSectionController extends GetxController {
  Rx<AudioSectionListModel> audiosectionListModel = AudioSectionListModel().obs;
  RxList<sectiondata.Result> sectionListData = <sectiondata.Result>[].obs;
  Rx<SectionBannerModel> sectionBannerModel = SectionBannerModel().obs;

  RxBool loadingBanner = false.obs;
  RxBool loadingSection = false.obs;
  RxInt cBannerIndex = 0.obs;
  RxInt? lastTabPosition = 0.obs;

  RxInt? totalRows = 0.obs;
  RxInt? totalPage = 0.obs;
  RxInt? currentPage = 0.obs;
  RxBool? isMorePage = false.obs;

  RxBool loadMore = false.obs;

  void setLoading(bool flagLoading) {
    loadingBanner.value = flagLoading;
    loadingSection.value = flagLoading;
  }

  void setTabPosition(int position) {
    lastTabPosition?.value = position;
  }

  void setCurrentBanner(int index) {
    cBannerIndex.value = index;
  }

  Future<void> getSectionBanner(String typeId, isHomePage) async {
    debugPrint("getSectionBanner typeId :==> $typeId");
    debugPrint("getSectionBanner isHomePage :==> $isHomePage");
    // loadingBanner.value = true;
    sectionBannerModel.value =
        await ApiService().audiobooksectionBanner(typeId, isHomePage);
    debugPrint("get_banner status :==> ${sectionBannerModel.value.status}");
    debugPrint("get_banner message :==> ${sectionBannerModel.value.message}");
    // loadingBanner.value = false;
  }

  // Fetch the audio section list
  Future<void> getAudioSectionList(
      String typeId, isHomePage, int pageno) async {
    debugPrint("getSectionList typeId :==> $typeId");
    debugPrint("getSectionList isHomePage :==> $isHomePage");
    loadingSection.value = true;
    audiosectionListModel.value =
        await ApiService().audiosectionList(typeId, isHomePage, pageno);
    debugPrint(
        "section_list status :==> ${audiosectionListModel.value.status}");
    debugPrint(
        "section_list message :==> ${audiosectionListModel.value.message}");

    if (audiosectionListModel.value.status == 200) {
      setPodcastPaginationData(
          audiosectionListModel.value.totalRows,
          audiosectionListModel.value.totalPage,
          audiosectionListModel.value.currentPage,
          audiosectionListModel.value.morePage);

      if (audiosectionListModel.value.result != null &&
          audiosectionListModel.value.result!.isNotEmpty) {
        // sectionListData.addAll(audiosectionListModel.value.result);
        final Map<int, sectiondata.Result> postMap = {};
        sectionListData.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        sectionListData.value = postMap.values.toList();
        setLoadMore(false);
      }
    }
    // loadingSection.value = false;
  }

  // Method to set the pagination data
  void setPodcastPaginationData(
      int? totalRows, int? totalPage, int? currentPage, bool? isMorePage) {
    this.totalRows?.value = totalRows ?? 0;
    this.totalPage?.value = totalPage ?? 0;
    this.currentPage?.value = currentPage ?? 0;
    this.isMorePage?.value = isMorePage ?? false;

    debugPrint("isMorePage ++ $isMorePage");
    debugPrint("totalrows ++ $totalRows");
    debugPrint("totalPage ++ $totalPage");
    debugPrint("currentPage ++ $currentPage");
  }

  // Method to control the "load more" feature
  void setLoadMore(bool loadmore) {
    loadMore.value = loadmore;
  }

  // Clear all the controller's data
  void clearController() {
    debugPrint("<================ clearController ================>");
    loadingBanner.value = false;
    loadingSection.value = false;
    cBannerIndex.value = 0;
    lastTabPosition?.value = 0;
    currentPage?.value = 0;
    sectionListData.clear();
    audiosectionListModel.value = AudioSectionListModel();
    sectionBannerModel.value = SectionBannerModel();
    totalPage?.value = 0;
  }
}
