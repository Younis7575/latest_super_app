import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:fuodz/spotify/spotify_controller/musicdetail_controler.dart';
import 'package:fuodz/spotify/spotify_controller/search_controler.dart';
import 'package:intl/intl.dart';

import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../model/searchlistmodel.dart';
import '../shimmer/shimmerutils.dart';
import '../utils/color.dart';
import '../utils/constant.dart';
import '../utils/dimens.dart';
import '../utils/strings.dart';
import '../utils/utils.dart';
import '../widget/myimage.dart';
import '../widget/mynetworkimg.dart';
import '../widget/mytext.dart';
import '../widget/nodata.dart';
import 'musicdetails.dart';

class Search extends StatefulWidget {
  final String? searchText;
  const Search({super.key, required this.searchText});

  @override
  State<Search> createState() => SearchState();
}

class SearchState extends State<Search> {
  final searchController = TextEditingController();
  // final MusicManager musicManager = MusicManager();
  String? currentPage;
  late ScrollController _scrollController;
  late SearcchControler searchcontroler;
  final SpeechToText _speechToText = SpeechToText();
  bool speechEnabled = false, 
  _isListening = false;
  String _lastWords = '';

  @override
  void initState() {
    _initSpeech();
    searchcontroler = Get.put(SearcchControler());
    searchController.text = widget.searchText ?? "";
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
    searchcontroler.selectedIndex;
    _getData();
    super.initState();
  }

  String formatNumber(int number) {
    return NumberFormat.compact().format(number);
  }

  _scrollListener() async {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (searchcontroler.searchCurrentPage.value) <
            (searchcontroler.searchTotalPage.value)) {
      debugPrint("Calling Set LoadMore");
      searchcontroler.setLoadMore(true);

      await _fetchData((searchcontroler.searchCurrentPage.value));
    }
  }

  /* Section Data Api */
  Future<void> _fetchData(int? nextPage) async {
    getTabData(searchcontroler.selectedIndex.value,
        (searchcontroler.selectedIndex) + 1, (nextPage ?? 0) + 1);
  }

  /// This has to happen only once per app
  void _initSpeech() async {
    speechEnabled = await _speechToText.initialize();
    setState(() {});
  }

  /// Each time to start a speech recognition session
  void _startListening() async {
    debugPrint("<============== _startListening ==============>");
    //await _speechToText.listen(onResult: _onSpeechResult);
    setState(() {
      _isListening = true;
    });
    Future.delayed(const Duration(seconds: 5), () {
      if (searchController.text.toString().isEmpty) {
        Utils.showSnackbar(context, "info", "speechnotavailable", true);
        _stopListening();
      }
    });
  }

  Future<void> getTabData(int position, type, nextpage) async {
    debugPrint("getTabData position ====> $position");
    await MusicdetailController(position);

    searchcontroler.getSearchVideo(searchController.text, type, nextpage);
  }

  Future<void> MusicdetailController(int tabPos) async {
    debugPrint("MusicDetailController tabPos ====> $tabPos");
    if (!mounted) return;
    searchcontroler.MusicDetailController(tabPos);
    debugPrint(
        "MusicDetailController selectedIndex ====> ${searchcontroler.selectedIndex}");
    debugPrint(
        "MusicDetailController lastTabPosition ====> ${searchcontroler.lastTabPosition}");
    if (searchcontroler.lastTabPosition == tabPos) {
      return;
    } else {
      searchcontroler.setTabPosition(tabPos);
    }
  }

  /// Manually stop the active speech recognition session
  /// Note that there are also timeouts that each platform enforces
  /// and the SpeechToText plugin supports setting timeouts on the
  /// listen method.
  void _stopListening() async {
    debugPrint("<============== _stopListening ==============>");
    _lastWords = '';
    _isListening = false;
    await _speechToText.stop();
  }

  /// This is the callback that the SpeechToText plugin calls when
  /// the platform returns recognized words.
  // void _onSpeechResult(SpeechRecognitionResult result) {
  //   debugPrint("<============== _onSpeechResult ==============>");
  //   setState(() async {
  //     //  _lastWords = result.recognizedWords;
  //     debugPrint("_lastWords ==============> $_lastWords");
  //     if (_lastWords.isNotEmpty && _isListening) {
  //       searchController.text = _lastWords.toString();
  //       _isListening = false;
  //       await searchcontroler.getSearchVideo(_lastWords.toString(), 1 as String,
  //           searchcontroler.searchCurrentPage);
  //       _lastWords = '';
  //     }
  //   });
  // }

  @override
  void dispose() {
    _stopListening();
    _scrollController.dispose();
    searchController.dispose();
    searchController.clear();
    super.dispose();
  }

  _getData() async {
    if ((widget.searchText ?? "").isNotEmpty) {
      // getTabData(0, 1, searcontroler.searchcurrentPage ?? 0);
      _fetchData(0);
    }
    Future.delayed(Duration.zero).then((value) {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: appBgColor,
        body: SafeArea(
          child: Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            color: appBgColor,
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  /* Search Box */
                  searchBox(),
                  const SizedBox(height: 20),
                  /* Searched Data */
                  Obx(() {
                    return Column(
                      children: [
                        Container(
                          margin: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                          width: MediaQuery.of(context).size.width,
                          height: 40,
                          child: Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    // searcontroler.setDataVisibility(true, false);
                                    searchcontroler.searchContentList;
                                    await getTabData(0, 1, 1);
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: MyText(
                                          color: white,
                                          text: "audiobooks",
                                          multilanguage: true,
                                          textalign: TextAlign.center,
                                          fontsizeNormal: 14,
                                          fontsizeWeb: 16,
                                          fontweight: FontWeight.w600,
                                          maxline: 2,
                                          overflow: TextOverflow.ellipsis,
                                          fontstyle: FontStyle.normal,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Visibility(
                                        // visible: searcontroler.isVideoClick,
                                        child: Container(
                                          width:
                                              MediaQuery.of(context).size.width,
                                          height: 2,
                                          color:
                                              searchcontroler.selectedIndex == 0
                                                  ? white
                                                  : appBgColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    // searcontroler.setDataVisibility(true, false);
                                    searchcontroler.searchContentList;
                                    await getTabData(1, 2, 1);
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: MyText(
                                          color: white,
                                          text: "novels",
                                          multilanguage: true,
                                          textalign: TextAlign.center,
                                          fontsizeNormal: 14,
                                          fontsizeWeb: 16,
                                          fontweight: FontWeight.w600,
                                          maxline: 1,
                                          overflow: TextOverflow.ellipsis,
                                          fontstyle: FontStyle.normal,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Visibility(
                                        // visible: searcontroler.isVideoClick,
                                        child: Container(
                                          width:
                                              MediaQuery.of(context).size.width,
                                          height: 2,
                                          color:
                                              searchcontroler.selectedIndex == 1
                                                  ? white
                                                  : appBgColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    // searcontroler.setDataVisibility(true, false);
                                    searchcontroler.searchContentList;
                                    await getTabData(2, 3, 1);
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: MyText(
                                          color: white,
                                          text: "music",
                                          multilanguage: true,
                                          textalign: TextAlign.center,
                                          fontsizeNormal: 14,
                                          fontsizeWeb: 16,
                                          fontweight: FontWeight.w600,
                                          maxline: 1,
                                          overflow: TextOverflow.ellipsis,
                                          fontstyle: FontStyle.normal,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Visibility(
                                        // visible: searcontroler.isVideoClick,
                                        child: Container(
                                          width:
                                              MediaQuery.of(context).size.width,
                                          height: 2,
                                          color:
                                              searchcontroler.selectedIndex == 2
                                                  ? white
                                                  : appBgColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    // searcontroler.setDataVisibility(true, false);
                                    searchcontroler.searchContentList;
                                    await getTabData(3, 4, 1);
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: MyText(
                                          color: white,
                                          text: "artist",
                                          multilanguage: true,
                                          textalign: TextAlign.center,
                                          fontsizeNormal: 14,
                                          fontsizeWeb: 16,
                                          fontweight: FontWeight.w600,
                                          maxline: 1,
                                          overflow: TextOverflow.ellipsis,
                                          fontstyle: FontStyle.normal,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Visibility(
                                        visible:
                                            searchcontroler.isVideoClick.value,
                                        child: Container(
                                          width:
                                              MediaQuery.of(context).size.width,
                                          height: 2,
                                          color:
                                              searchcontroler.selectedIndex == 3
                                                  ? white
                                                  : appBgColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    // searcontroler.setDataVisibility(false, true);
                                    searchcontroler.searchContentList;
                                    await getTabData(4, 5, 1);
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: MyText(
                                          color: white,
                                          text: "users",
                                          textalign: TextAlign.center,
                                          fontsizeNormal: 14,
                                          fontsizeWeb: 16,
                                          fontweight: FontWeight.w600,
                                          multilanguage: true,
                                          maxline: 1,
                                          overflow: TextOverflow.ellipsis,
                                          fontstyle: FontStyle.normal,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Visibility(
                                        // visible: searcontroler.isShowClick,
                                        child: Container(
                                          width:
                                              MediaQuery.of(context).size.width,
                                          height: 2,
                                          color:
                                              searchcontroler.selectedIndex == 4
                                                  ? white
                                                  : appBgColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        /* AdMob Banner */
                        Utils.showBannerAd(context),
                        const SizedBox(height: 22),
                        Obx(() {
                          if (searchcontroler.loading.value &&
                              !searchcontroler.loadMore.value) {
                            return _shimmerSearch();
                          } else {
                            return _buildVideoUI();
                          }
                        }),
                      ],
                    );
                  }),
                  const SizedBox(height: 22),
                ],
              ),
            ),
          ),
        ),
      ),
      Utils.buildMusicPanel(context),
    ]);
  }

  Widget searchBox() {
    return Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(5),
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            width: 50,
            height: 55,
            alignment: Alignment.center,
            child: MyImage(
              width: 16,
              height: 16,
              imagePath: "backwith_bg.png",
            ),
          ),
        ),
        Expanded(
          child: Container(
            width: MediaQuery.of(context).size.width,
            height: 55,
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
            decoration: BoxDecoration(
              color: textFieldBG,
              // border: Border.all(
              //   color: colorPrimary,
              //   width: 0.5,
              // ),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              alignment: Alignment.center,
              child: TextField(
                onChanged: (value) async {
                  if (value.isNotEmpty) {
                    searchcontroler.setLoading(true);
                    await searchcontroler.getSearchVideo(value.toString(),
                        1 as String, searchcontroler.searchCurrentPage);
                  }
                  if (value.isEmpty) {
                    await _getData();
                  }
                },
                textInputAction: TextInputAction.done,
                obscureText: false,
                controller: searchController,
                keyboardType: TextInputType.text,
                maxLines: 1,
                style: const TextStyle(
                  color: white,
                  fontSize: 16,
                  overflow: TextOverflow.ellipsis,
                  fontWeight: FontWeight.w500,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  filled: true,
                  fillColor: textFieldBG,
                  hintStyle: TextStyle(
                    color: gray,
                    fontSize: 15,
                    overflow: TextOverflow.ellipsis,
                    fontWeight: FontWeight.w500,
                  ),
                  hintText: searchHint,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoUI() {
    return Obx(() {
      final searchcontroler = Get.put(SearcchControler());

      // Uncomment if loading indicator is needed
      // if (searcontroler.loading) {
      //   debugPrint("SHimmer Calling ");
      //   return _shimmerSearch();
      // }

      if (searchcontroler.searchModel.value.status == 200) {
        if ((searchcontroler.searchContentList.length) > 0) {
          return Column(
            children: [
              AlignedGridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                itemCount: (searchcontroler.searchContentList.length),
                padding: const EdgeInsets.only(left: 20, right: 20),
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (BuildContext context, int position) {
                  return Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(4),
                      onTap: () {
                        if (searchcontroler.selectedIndex == 3) {
                          // Navigator.push(
                          //     context,
                          //     MaterialPageRoute(
                          //         builder: (context) => AuthorProfile(
                          //               artistID: searchcontroler
                          //                   .searchContentList[position].id,
                          //             )));
                        } else if (searchcontroler.selectedIndex == 4) {
                          // Navigator.push(
                          //     context,
                          //     MaterialPageRoute(
                          //         builder: (context) => MyProfile(
                          //               type: 'otherUser',
                          //               userid: searchcontroler
                          //                   .searchContentList[position].id
                          //                   .toString(),
                          //             )));
                        } else if (searchcontroler.selectedIndex == 0 ||
                            searchcontroler.selectedIndex == 1) {
                          Utils.openDetails(
                            context: context,
                            videoId: searchcontroler
                                    .searchContentList[position].id ??
                                0,
                            videoType: searchcontroler
                                    .searchContentList[position].contentType ??
                                0,
                          );
                        } else if (searchcontroler.selectedIndex == 2) {
                          playAudio(
                            playingType: searchcontroler
                                    .searchContentList[position].contentType
                                    .toString() ??
                                "",
                            episodeid: searchcontroler
                                    .searchContentList[position].id
                                    .toString() ??
                                "",
                            contentid: searchcontroler
                                    .searchContentList[position].id
                                    .toString() ??
                                "",
                            position: position,
                            sectionBannerList:
                                searchcontroler.searchContentList,
                            contentName: searchcontroler
                                    .searchContentList[position].title
                                    .toString() ??
                                "",
                            isBuy: "1",
                          );
                        }
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width,
                            height: 150,
                            alignment: Alignment.center,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              clipBehavior: Clip.antiAliasWithSaveLayer,
                              child: MyNetworkImage(
                                imageUrl: (searchcontroler.selectedIndex == 4 ||
                                        searchcontroler.selectedIndex == 3)
                                    ? (searchcontroler
                                            .searchContentList[position].image
                                            .toString() ??
                                        "")
                                    : (searchcontroler
                                            .searchContentList[position]
                                            .landscapeImg
                                            .toString() ??
                                        ""),
                                fit: BoxFit.fill,
                                imgHeight: MediaQuery.of(context).size.height,
                                imgWidth: MediaQuery.of(context).size.width,
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          MyText(
                            maxline: 2,
                            color: white,
                            text: searchcontroler.selectedIndex == 3
                                ? (searchcontroler
                                        .searchContentList[position].userName
                                        .toString() ??
                                    "")
                                : searchcontroler.selectedIndex == 4
                                    ? (searchcontroler
                                                    .searchContentList[position]
                                                    .fullName
                                                    .toString() ??
                                                "")
                                            .isEmpty
                                        ? (searchcontroler
                                            .searchContentList[position]
                                            .userName
                                            .toString())
                                        : (searchcontroler
                                                .searchContentList[position]
                                                .fullName
                                                .toString() ??
                                            "")
                                    : searchcontroler
                                            .searchContentList[position].title
                                            .toString() ??
                                        "",
                            fontsizeNormal: 14,
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          searchcontroler.selectedIndex == 3 ||
                                  searchcontroler.selectedIndex == 4
                              ? const SizedBox.shrink()
                              : searchcontroler.selectedIndex == 2
                                  ? MyText(
                                      maxline: 1,
                                      fontsizeWeb: 14,
                                      color: primaryDark,
                                      text:
                                          "${formatNumber(searchcontroler.searchContentList?[position].totalPlayed ?? 0)} Play",
                                      fontsizeNormal: 12,
                                    )
                                  : MyText(
                                      maxline: 1,
                                      color: primaryDark,
                                      text:
                                          "${formatNumber(searchcontroler.searchContentList?[position].totalUserPlay ?? 0)} Play",
                                      fontsizeNormal: 12,
                                    )
                        ],
                      ),
                    ),
                  );
                },
              ),
              Obx(() {
                if (searchcontroler.loadMore.value) {
                  return Container(
                    height: 50,
                    margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                    child: Utils.pageLoader(),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              }),
            ],
          );
        } else {
          return const NoData(title: "nodata", subTitle: "");
        }
      } else {
        return const SizedBox(
            height: 500, child: NoData(title: "nodata", subTitle: ""));
      }
    });
  }

  Widget _shimmerSearch() {
    return ShimmerUtils.normalVerticalGrid(
        context, Dimens.heightLand, Dimens.widthLand, 2, kIsWeb ? 40 : 20);
  }

  /* PlayAudio Player */
  Future<void> playAudio({
    required String playingType,
    required String episodeid,
    required String contentid,
    String? podcastimage,
    String? contentUserid,
    required int position,
    required List<Result>? sectionBannerList,
    dynamic playlistImages,
    required String contentName,
    required String? isBuy,
  }) async {
    debugPrint("playingType =====>>>>>> ? $playingType");
    debugPrint("episodeid =====>>>>>> ? $episodeid");
    debugPrint("contentid =====>>>>>> ? $contentid");
    debugPrint("podcastimage =====>>>>>> ? $podcastimage");
    debugPrint("contentUserid =====>>>>>> ? $contentUserid");
    debugPrint("position =====>>>>>> ? $position");
    debugPrint(
        "sectionBannerList =====>>>>>> ? ${jsonEncode(sectionBannerList)}");
    debugPrint("playlistImages =====>>>>>> ? $playlistImages");
    debugPrint("contentName =====>>>>>> ? $contentName");

    /* Only Music Direct Play*/
    if (Constant.userID != null) {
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
    } else {
      Utils.openLogin(context: context, isHome: false, isReplace: false);
    }
  }

  addView(contentType, contentId) async {
    final musicDetailProvider = Get.put(MusicDetailController());
    await musicDetailProvider.getAddContentPlay('3', '0', '0', contentId);
  }
}
