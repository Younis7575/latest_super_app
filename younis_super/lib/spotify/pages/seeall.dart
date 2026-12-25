import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/spotify/spotify_controller/musicdetail_controler.dart';
import 'package:fuodz/spotify/utils/musicmanager.dart';
import 'package:fuodz/spotify/widget/mytext.dart';
import 'package:fuodz/spotify/spotify_controller/seall_controler.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
//import 'package:provider/provider.dart';

import '../model/episodebycontentmodel.dart';
import '../shimmer/shimmerwidget.dart';
import '../utils/color.dart';
import '../utils/dimens.dart';
import '../utils/utils.dart';
import '../widget/mynetworkimg.dart';
import '../widget/nodata.dart';
import 'musicdetails.dart';
import 'package:get/get.dart';

class SeeAll extends StatefulWidget {
  final String? title, contentType, sectionId;
  final bool isRent;
  const SeeAll({
    super.key,
    required this.title,
    required this.isRent,
    this.contentType,
    required this.sectionId,
  });

  @override
  State<SeeAll> createState() => _SeeAllState();
}

class _SeeAllState extends State<SeeAll> {
  // final MusicManager musicManager = MusicManager();
  late SeeAllController seeAllcontroler;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    // Initialize the controller using Get.put() to register it
    seeAllcontroler = Get.put(SeeAllController());

    _sectionDetailMusic(0);

    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
  }

  _scrollListener() async {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange) {
      seeAllcontroler.setSeeAllLoadMore(true);

      if ((seeAllcontroler.sectiondatacurrentPage.value) <
          (seeAllcontroler.sectiondatatotalPage.value)) {
        debugPrint("load more Music====>");
        _sectionDetailMusic(seeAllcontroler.sectiondatacurrentPage.value);
      }
    }
  }

  Future<void> _sectionDetailMusic(int? nextPage) async {
    debugPrint("isMorePage  ======> ${seeAllcontroler.sectiondataisMorePage}");
    debugPrint("currentPage ======> ${seeAllcontroler.sectiondatacurrentPage}");
    debugPrint("totalPage   ======> ${seeAllcontroler.sectiondatatotalPage}");
    debugPrint("nextpage   ======> $nextPage");
    debugPrint("Call MyCourse");
    debugPrint("Pageno:== ${(nextPage ?? 0) + 1}");
    await seeAllcontroler.getSeactionDetail(
        widget.sectionId, (nextPage ?? 0) + 1);
  }

  @override
  void dispose() {
    seeAllcontroler.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Scaffold(
            backgroundColor: appBgColor,
            appBar: Utils()
                .otherPageAppBar(context, widget.title.toString(), false),
            body: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              child: buildItem(),
            ),
          ),
        ),
        Utils.buildMusicPanel(context),
      ],
    );
  }

  Widget buildItem() {
    return Obx(() {
      if (seeAllcontroler.loading && !seeAllcontroler.seeallLoadMore.value) {
        return buildShimmer();
      } else {
        if (seeAllcontroler.musicSeeAllModel.value.status == 200 &&
            seeAllcontroler.sectionDataList != null) {
          if ((seeAllcontroler.sectionDataList?.length ?? 0) > 0) {
            return Column(
              children: [
                MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    child: ResponsiveGridList(
                      minItemWidth: 120,
                      // minItemsPerRow: setListCount(),
                      maxItemsPerRow: 1,
                      horizontalGridSpacing: 10,
                      verticalGridSpacing: 50,
                      listViewBuilderOptions: ListViewBuilderOptions(
                        scrollDirection: Axis.vertical,
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                      ),
                      children: List.generate(
                          seeAllcontroler.sectionDataList?.length ?? 0,
                          (index) {
                        return setLayout(
                            index, seeAllcontroler.sectionDataList);
                      }),
                    ),
                  ),
                ),
                if (seeAllcontroler.seeallLoadMore.value)
                  Container(
                    height: 50,
                    margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                    child: Utils.pageLoader(),
                  )
                else
                  const SizedBox.shrink(),
              ],
            );
          } else {
            return const NoData(title: "nodata", subTitle: "");
          }
        } else if (seeAllcontroler.musicSeeAllModel.value.status == null) {
          return SizedBox(height: 300, child: Utils.pageLoader());
        } else {
          return const NoData(title: "nodata", subTitle: "");
        }
      }
    });
  }

  Widget setLayout(index, sectionDataList) {
    return buildMusic(index, sectionDataList);
  }

  int setListCount() {
    if (widget.contentType == "1") {
      return 1;
    } else if (widget.contentType == "2") {
      return 2;
    } else if (widget.contentType == "3") {
      return 3;
    } else if (widget.contentType == "4") {
      return 2;
    } else {
      return 0;
    }
  }

/* Music Layout */
  Widget buildMusic(int index, List<Result>? sectionDataList) {
    return CustomOutline(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: InkWell(
          onTap: () {
            playAudio(
                playingType: sectionDataList?[index].contentType.toString() ?? "",
                episodeid: sectionDataList?[index].id.toString() ?? "",
                contentid: sectionDataList?[index].id.toString() ?? "",
                position: index,
                sectionBannerList: sectionDataList ?? [],
                contentName: sectionDataList?[index].title.toString() ?? "",
                isBuy: sectionDataList?[index].isBuy.toString() ?? "",
                context: context);
          },
          child: SizedBox(
            width: MediaQuery.of(context as BuildContext).size.width * 0.70,
            height: 70,
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: MyNetworkImage(
                      fit: BoxFit.fill,
                      imgWidth: 55,
                      imgHeight: 55,
                      imageUrl:
                          sectionDataList?[index].portraitImg.toString() ?? ""),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MyText(
                          color: colorAccent,
                          multilanguage: false,
                          text: sectionDataList?[index].title.toString() ?? "",
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textTitle,
                          fontsizeWeb: Dimens.textTitle,
                          // inter: false,
                          maxline: 1,
                          fontweight: FontWeight.w500,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal),
                      const SizedBox(height: 8),
                      MyText(
                          color: white,
                          multilanguage: false,
                          text:
                              sectionDataList?[index].description.toString() ?? "",
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textSmall,
                          fontsizeWeb: Dimens.textSmall,
                          // inter: false,
                          maxline: 1,
                          fontweight: FontWeight.w400,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

/* All Shimmer */
  Widget buildShimmer() {
    return Column(
      children: [
        if (seeAllcontroler.seeallLoadMore.value)
          Container(
            height: 50,
            margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
            child: Utils.pageLoader(),
          )
        else
          const SizedBox.shrink(),
      ],
    );
  }

  setShimmer() {
    return buildMusicShimmer();
  }

  Widget buildMusicShimmer() {
    return SizedBox(
      width: MediaQuery.of(context as BuildContext).size.width * 0.70,
      height: 55,
      child: const Row(
        children: [
          ShimmerWidget.roundrectborder(
            width: 55,
            height: 55,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerWidget.roundrectborder(
                  width: 200,
                  height: 8,
                ),
                SizedBox(height: 8),
                ShimmerWidget.roundrectborder(
                  width: 200,
                  height: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRadioShimmer() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(5, 0, 5, 0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ShimmerWidget.circular(
            width: 90,
            height: 90,
            shape: BoxShape.circle,
          ),
          SizedBox(height: 10),
          ShimmerWidget.roundrectborder(
            width: 80,
            height: 8,
          ),
        ],
      ),
    );
  }

  Widget buildPodcastShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(5, 0, 5, 0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ShimmerWidget.roundrectborder(
            width: MediaQuery.of(context as BuildContext).size.width,
            height: 100,
          ),
          const SizedBox(height: 10),
          const ShimmerWidget.roundrectborder(
            width: 100,
            height: 8,
          ),
        ],
      ),
    );
  }

  Widget buildPlaylistShimmer() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(5, 0, 5, 0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ShimmerWidget.rectangular(height: 150, width: 160),
          SizedBox(height: 10),
          ShimmerWidget.roundrectborder(height: 8, width: 140),
        ],
      ),
    );
  }

  Future<void> playAudio({
    required String playingType,
    required String episodeid,
    required String contentid,
    String? podcastimage,
    String? contentUserid,
    required int position,
    dynamic sectionBannerList,
    dynamic playlistImages,
    required String contentName,
    required String? isBuy,
    required BuildContext context, // Add context to the function arguments
  }) async {
    final musicManager = Get.put(MusicManager(context)); // Use 'context' here

    musicManager.setInitialMusic(
        position,
        playingType,
        sectionBannerList,
        contentid,
        addView(playingType, contentid),
        false,
        0,
        isBuy ?? "",
        1,
        "music",
        "0");
  }

  Future<void> addView(contentType, contentId) async {
    // Initialize the controller
    final audiototalplayprovider = Get.put(MusicDetailController());

    // Make the API call
    await audiototalplayprovider.getAddContentPlay(
      3.toString(),
      0.toString(),
      0.toString(),
      contentId,
    );
  }
}
