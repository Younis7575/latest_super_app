import 'package:get/get.dart';
import 'package:fuodz/spotify/model/contentdetailmodel.dart' as content;
import 'package:fuodz/spotify/model/episodebycontentmodel.dart' as section;
import '../../social/helper/imports/common_import.dart';
import '../model/contentdetailmodel.dart';
import '../model/episodebycontentmodel.dart';
import '../webservice/apiservices.dart';

class SeeAllController extends GetxController {
  // Reactive Variables
  var seealldetailModel = ContentDetailsModel().obs;
  var musicSeeAllModel = EpisodeByContentModel().obs;
  var contentList = <content.Result>[].obs;
  var sectionDataList = <section.Result>[].obs;

  // Loading States
  var isLoading = false.obs;
  var loadMore = false.obs;
  var seeallLoadMore = false.obs;

  // Pagination Variables
  var totalRows = 0.obs;
  var totalPage = 0.obs;
  var currentPage = 0.obs;
  var isMorePage = false.obs;

  // Section Data Pagination Variables
  var sectiondatatotalRows = 0.obs;
  var sectiondatatotalPage = 0.obs;
  var sectiondatacurrentPage = 0.obs;
  var sectiondataisMorePage = false.obs;

  get loading => false;

  // Get See All Data
  Future<void> getSeeAllData(int sectionId, int pageNo) async {
    // isLoading.value = true;
    seealldetailModel.value = await ApiService().seeall(sectionId, pageNo);
    if (seealldetailModel.value.status == 200) {
      setPagination(
        seealldetailModel.value.totalRows,
        seealldetailModel.value.totalPage,
        seealldetailModel.value.currentPage,
        seealldetailModel.value.morePage,
      );

      if (seealldetailModel.value.result != null &&
          (seealldetailModel.value.result?.length ?? 0) > 0) {
        debugPrint(
            "seealldetailModel length :==> ${seealldetailModel.value.result?.length}");
        contentList.assignAll(seealldetailModel.value.result
                ?.map((e) => e ?? content.Result())
                .toList() ??
            []);
        final Map<int, content.Result> postMap = {};
        contentList.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        contentList.assignAll(postMap.values.toList());
        debugPrint("contentList length :==> ${contentList.length}");
        setLoadMore(false);
      }
    }
    // isLoading.value = false;
  }

  // Set Pagination Data
  void setPagination(
      int? totalRows, int? totalPage, int? currentPage, bool? morePage) {
    this.totalRows.value = totalRows ?? 0;
    this.totalPage.value = totalPage ?? 0;
    this.currentPage.value = currentPage ?? 0;
    isMorePage.value = morePage ?? false;
  }

  // Get Section Data
  Future<void> getSectionDetail(int sectionId, int pageNo) async {
    // isLoading.value = true;
    musicSeeAllModel.value =
        await ApiService().episodeMusicBySection(sectionId, pageNo);
    if (musicSeeAllModel.value.status == 200) {
      setSectionDataPaginationData(
        musicSeeAllModel.value.totalRows,
        musicSeeAllModel.value.totalPage,
        musicSeeAllModel.value.currentPage,
        musicSeeAllModel.value.morePage,
      );

      if (musicSeeAllModel.value.result != null &&
          (musicSeeAllModel.value.result?.length ?? 0) > 0) {
        debugPrint(
            "followingModel length :==> ${musicSeeAllModel.value.result?.length}");
        sectionDataList.assignAll(musicSeeAllModel.value.result
                ?.map((e) => e ?? section.Result())
                .toList() ??
            []);
        final postMap = <int, section.Result>{};
        sectionDataList.forEach((item) {
          postMap[item?.id ?? 0] = item;
        });
        sectionDataList.assignAll(postMap.values.toList());
        debugPrint("sectionDataList length :==> ${sectionDataList.length}");
        setSeeAllLoadMore(false);
      }
    }
    // isLoading.value = false;
  }

  // Set Section Data Pagination Data
  void setSectionDataPaginationData(
      int? sectiondatatotalRows,
      int? sectiondatatotalPage,
      int? sectiondatacurrentPage,
      bool? sectiondataisMorePage) {
    // sectiondatatotalRows!.value = sectiondatatotalRows ?? 0;
    // sectiondatatotalPage!.value = sectiondatatotalPage ?? 0;
    // sectiondatacurrentPage.value = sectiondatacurrentPage ?? 0;
    // sectiondataisMorePage.value = sectiondataisMorePage ?? false;
  }

  // Set Load More
  void setSeeAllLoadMore(bool seeallLoadMore) {
    this.seeallLoadMore.value = seeallLoadMore;
  }

  Future<void> getSeactionDetail(sectionId, pageNo) async {
    loadingString = "true";

    // Fetch the data from the API
    EpisodeByContentModel model =
        await ApiService().episodeMusicBySection(sectionId, pageNo);

    // Wrap the result in Rx<EpisodeByContentModel> to avoid type casting error
    musicSeeAllModel.value = model;

    // Proceed with the rest of your logic
    if (musicSeeAllModel.value.status == 200) {
      setSectionDataPaginationData(
          musicSeeAllModel.value.totalRows,
          musicSeeAllModel.value.totalPage,
          musicSeeAllModel.value.currentPage,
          musicSeeAllModel.value.morePage);

      if (musicSeeAllModel.value.result != null &&
          (musicSeeAllModel.value.result?.length ?? 0) > 0) {
        debugPrint(
            "followingModel length :==> ${(musicSeeAllModel.value.result?.length ?? 0)}");
        debugPrint('Now on page ==========> $sectiondatacurrentPage');

        for (var i = 0; i < (musicSeeAllModel.value.result?.length ?? 0); i++) {
          sectionDataList
              ?.add(musicSeeAllModel.value.result?[i] ?? section.Result());
        }

        // Ensure there are no duplicates in sectionDataList
        final Map<int, section.Result> postMap = {};
        sectionDataList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });

        // Optionally replace sectionDataList with unique values from postMap
        // sectionDataList = postMap.values.toList();

        debugPrint(
            "followFollowingList length :==> ${(sectionDataList?.length ?? 0)}");
        setSeeAllLoadMore(false);
      }
    }
  }

  // Clear Provider
  void clearProvider() {
    seealldetailModel.value = ContentDetailsModel();
    musicSeeAllModel.value = EpisodeByContentModel();
    contentList.clear();
    sectionDataList.clear();
    // isLoading.value = false;
    currentPage.value = 0;
    totalPage.value = 0;
  }

  // Set Load More
  void setLoadMore(bool loadMore) {
    this.loadMore.value = loadMore;
  }
}
