import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:fuodz/spotify/spotify_controller/watchlist_controler.dart';
import 'package:fuodz/spotify/shimmer/shimmerutils.dart';
import 'package:fuodz/spotify/utils/constant.dart';
import 'package:fuodz/spotify/utils/dimens.dart';
import 'package:fuodz/spotify/utils/utils.dart';
import 'package:fuodz/spotify/widget/myimage.dart';
import 'package:fuodz/spotify/widget/mynetworkimg.dart';
import 'package:fuodz/spotify/widget/mytext.dart';
import 'package:fuodz/spotify/widget/nodata.dart';
import 'package:get/get.dart';
import 'package:social_share/social_share.dart';

import '../utils/color.dart';

class MyWatchlist extends StatefulWidget {
  const MyWatchlist({super.key});

  @override
  State<MyWatchlist> createState() => _MyWatchlistState();
}

class _MyWatchlistState extends State<MyWatchlist>
    with TickerProviderStateMixin {
  late WatchlistController watchlistcontroler;
  late ScrollController _scrollController;

  @override
  void initState() {
    watchlistcontroler =
        Get.find()<WatchlistController>(context, listen: false);
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
    watchlistcontroler.setLoading(true);
    _getData(0, 1, 1);
    super.initState();
  }

  _scrollListener() async {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange) {
      if ((watchlistcontroler.currentPage.value) <
          (watchlistcontroler.totalPage.value)) {
        watchlistcontroler.setLoadMore(true);
        await fetchWatchListData((watchlistcontroler.currentPage.value ?? 0));
      }
    }
  }

  fetchWatchListData(int? nextPage) async {
    await watchlistcontroler.getWatchlist(
        (watchlistcontroler.selectedIndex + 1) as String, (nextPage ?? 0) + 1);
  }

  _getData(tabPos, int contentType, int pageNo) async {
    watchlistcontroler.MusicDetailController(tabPos);
    watchlistcontroler.getWatchlist(contentType as String, pageNo);
  }

  @override
  void dispose() {
    watchlistcontroler.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBgColor,
      appBar: Utils.myAppBarWithBack(context, "watchlist", true, true),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                backgroundColor: white,
                color: complimentryColor,
                displacement: 80,
                onRefresh: () async {
                  await Future.delayed(const Duration(milliseconds: 1500))
                      .then((value) {
                    _getData(0, watchlistcontroler.selectedIndex.value, 1);
                  });
                },
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(top: 12, bottom: 12),
                  child: Column(
                    children: [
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
                                        watchlistcontroler.watchDataList;
                                        await _getData(0, 1, 1);
                                      },
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                            child: Container(
                                              width: MediaQuery.of(context)
                                                  .size
                                                  .width,
                                              height: 2,
                                              color: watchlistcontroler
                                                          .selectedIndex ==
                                                      0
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
                                        watchlistcontroler.watchDataList;
                                        await _getData(1, 2, 1);
                                      },
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                            child: Container(
                                              width: MediaQuery.of(context)
                                                  .size
                                                  .width,
                                              height: 2,
                                              color: watchlistcontroler
                                                          .selectedIndex ==
                                                      1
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
                            Obx(() {
                              if (watchlistcontroler.loading.value &&
                                  !watchlistcontroler.loadMore.value) {
                                return ShimmerUtils.buildWatchlistShimmer(
                                    context, 10);
                              } else {
                                if (watchlistcontroler
                                            .watchlistModel.value.status ==
                                        200 &&
                                    watchlistcontroler
                                            .watchlistModel.value.result !=
                                        null) {
                                  if (watchlistcontroler
                                      .watchDataList.isNotEmpty) {
                                    return watchlistitems();
                                  } else {
                                    return const NoData(
                                      title: 'browse_now_watch_later',
                                      subTitle: 'watchlist_note',
                                    );
                                  }
                                } else {
                                  return const NoData(
                                    title: 'browse_now_watch_later',
                                    subTitle: 'watchlist_note',
                                  );
                                }
                              }
                            }),
                          ],
                        );
                      }),
                      Obx(() {
                        if (watchlistcontroler.loadMore.value) {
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
                  ),
                ),
              ),
            ),
            /* AdMob Banner */
            Container(
              child: Utils.showBannerAd(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget watchlistitems() {
    return AlignedGridView.count(
      shrinkWrap: true,
      crossAxisCount: 1,
      crossAxisSpacing: 0,
      mainAxisSpacing: 8,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: watchlistcontroler.watchDataList.length,
      itemBuilder: (BuildContext context, int position) {
        return _buildWatchlistItem(position);
      },
    );
  }

  Widget _buildWatchlistItem(position) {
    return Container(
      width: MediaQuery.of(context).size.width,
      constraints: BoxConstraints(minHeight: Dimens.heightWatchlist),
      color: lightBlack,
      child: Row(
        children: [
          _buildImage(position),
          _buildDetails(position),
        ],
      ),
    );
  }

  Widget _buildImage(int position) {
    return Container(
      constraints: BoxConstraints(
        minHeight: Dimens.heightWatchlist,
        maxWidth: MediaQuery.of(context).size.width * 0.44,
      ),
      child: Stack(
        alignment: AlignmentDirectional.bottomStart,
        children: [
          Container(
            constraints: BoxConstraints(
              minHeight: Dimens.heightWatchlist,
              maxWidth: MediaQuery.of(context).size.width,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(0),
              onTap: () {
                debugPrint("Clicked on position ==> $position");
                Utils.openDetails(
                  context: context,
                  videoId: watchlistcontroler.watchDataList[position].id ?? 0,
                  // upcomingType: 0,
                  videoType:
                      watchlistcontroler.watchDataList[position].contentType ??
                          0,
                );
              },
              child: MyNetworkImage(
                imageUrl: (watchlistcontroler
                                .watchDataList[position].landscapeImg ??
                            "")
                        .isNotEmpty
                    ? (watchlistcontroler
                            .watchDataList[position].landscapeImg ??
                        "")
                    : (watchlistcontroler.watchDataList[position].portraitImg ??
                        ""),
                fit: BoxFit.fill,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetails(int position) {
    return Flexible(
      child: Container(
        constraints: BoxConstraints(
          minHeight: Dimens.heightWatchlist,
          maxWidth: MediaQuery.of(context).size.width * 0.66,
        ),
        child: Stack(
          children: [
            Container(
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.all(8),
              child: MyText(
                color: white,
                text: watchlistcontroler.watchDataList[position].title ?? "",
                textalign: TextAlign.start,
                maxline: 2,
                overflow: TextOverflow.ellipsis,
                fontsizeNormal: 13,
                fontweight: FontWeight.w600,
                fontstyle: FontStyle.normal,
              ),
            ),
            Positioned(
              bottom: 10,
              right: 10,
              child: InkWell(
                onTap: () {
                  _buildVideoMoreDialog(position);
                },
                child: Container(
                  width: 25,
                  height: 25,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(6),
                  child: MyImage(
                    width: 18,
                    height: 18,
                    imagePath: "ic_more.png",
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _buildVideoMoreDialog(position) {
    showModalBottomSheet(
      context: context,
      backgroundColor: lightBlack,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(0)),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      builder: (BuildContext context) {
        return Wrap(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(23),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  /* Title */
                  MyText(
                    text:
                        watchlistcontroler.watchDataList[position].title ?? "",
                    multilanguage: false,
                    fontsizeNormal: 18,
                    fontsizeWeb: 20,
                    color: white,
                    fontstyle: FontStyle.normal,
                    fontweight: FontWeight.w700,
                    maxline: 2,
                    overflow: TextOverflow.ellipsis,
                    textalign: TextAlign.start,
                  ),
                  /* Add to Watchlist / Remove from Watchlist */
                  InkWell(
                    borderRadius: BorderRadius.circular(5),
                    onTap: () async {
                      Navigator.pop(context);
                      debugPrint(
                          "isBookmark ====> ${watchlistcontroler.watchDataList[position].isBookmark ?? 0}");
                      if (Constant.userID != null) {
                        await watchlistcontroler.setBookMark(
                          context,
                          position,
                          (watchlistcontroler
                                  .watchDataList[position].contentType ??
                              0) as String,
                          watchlistcontroler.watchDataList[position].id ?? 0,
                        );
                      } else {
                        if ((kIsWeb || Constant.isTV)) {
                          Utils.buildWebAlertDialog(context, "login", "").then(
                              (value) => _getData(0,
                                  watchlistcontroler.selectedIndex as int, 1));
                          return;
                        }
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (context) {
                        //       return const LoginSocial(
                        //         ishome: false,
                        //       );
                        //     },
                        //   ),
                        // );
                      }
                    },
                    child: _buildDialogItems(
                      icon: ((watchlistcontroler
                                      .watchDataList[position].isBookmark ??
                                  0) ==
                              1)
                          ? "watchlist_remove.png"
                          : "ic_plus.png",
                      title: ((watchlistcontroler
                                      .watchDataList[position].isBookmark ??
                                  0) ==
                              1)
                          ? "remove_from_watchlist"
                          : "add_to_watchlist",
                      isMultilang: true,
                    ),
                  ),

                  /* Video Share */
                  InkWell(
                    borderRadius: BorderRadius.circular(5),
                    onTap: () async {
                      Navigator.pop(context);
                      _buildShareWithDialog(position);
                    },
                    child: _buildDialogItems(
                      icon: "ic_share.png",
                      title: "share",
                      isMultilang: true,
                    ),
                  ),

                  /* View Details */
                  InkWell(
                    borderRadius: BorderRadius.circular(5),
                    onTap: () async {
                      Navigator.pop(context);
                      debugPrint("Clicked on position :==> $position");
                      Utils.openDetails(
                        context: context,
                        videoId:
                            watchlistcontroler.watchDataList[position].id ?? 0,
                        // upcomingType: 0,
                        videoType: watchlistcontroler
                                .watchDataList[position].contentType ??
                            0,
                        // typeId: watchlistProvider
                        //         .watchlistModel.result?[position].typeId ??
                        //     0,
                      );
                    },
                    child: _buildDialogItems(
                      icon: "ic_info.png",
                      title: "view_details",
                      isMultilang: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  _buildShareWithDialog(position) {
    showModalBottomSheet(
      context: context,
      backgroundColor: lightBlack,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(0)),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      builder: (BuildContext context) {
        return Wrap(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(23),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  MyText(
                    text:
                        watchlistcontroler.watchDataList[position].title ?? "",
                    multilanguage: false,
                    fontsizeNormal: 18,
                    fontsizeWeb: 20,
                    color: white,
                    fontstyle: FontStyle.normal,
                    fontweight: FontWeight.w700,
                    maxline: 2,
                    overflow: TextOverflow.ellipsis,
                    textalign: TextAlign.start,
                  ),
                  const SizedBox(height: 5),
                  /* SMS */
                  InkWell(
                    borderRadius: BorderRadius.circular(5),
                    onTap: () {
                      Navigator.pop(context);
                      if (Platform.isAndroid) {
                        Utils.redirectToUrl(
                            'sms:?body=${Uri.encodeComponent("Hey! I'm watching ${watchlistcontroler.watchDataList[position].title ?? ""}. Check it out now on ${Constant.appName}! \nhttps://play.google.com/store/apps/details?id=${Constant.appPackageName} \n")}');
                      } else if (Platform.isIOS) {
                        Utils.redirectToUrl(
                            'sms:&body=${Uri.encodeComponent("Hey! I'm watching ${watchlistcontroler.watchDataList[position].title ?? ""}. Check it out now on ${Constant.appName}! \nhttps://apps.apple.com/us/app/${Constant.appName.toLowerCase()}/${Constant.appPackageName} \n")}');
                      }
                    },
                    child: _buildDialogItems(
                      icon: "ic_sms.png",
                      title: "sms",
                      isMultilang: true,
                    ),
                  ),

                  /* Instgram Stories */
                  InkWell(
                    borderRadius: BorderRadius.circular(5),
                    onTap: () {
                      Navigator.pop(context);
                      Utils.shareApp(Platform.isIOS
                          ? "Hey! I'm watching ${watchlistcontroler.watchDataList[position].title ?? ""}. Check it out now on ${Constant.appName}! \nhttps://apps.apple.com/us/app/${Constant.appName.toLowerCase()}/${Constant.appPackageName} \n"
                          : "Hey! I'm watching ${watchlistcontroler.watchDataList[position].title ?? ""}. Check it out now on ${Constant.appName}! \nhttps://play.google.com/store/apps/details?id=${Constant.appPackageName} \n");
                    },
                    child: _buildDialogItems(
                      icon: "ic_insta.png",
                      title: "instagram_stories",
                      isMultilang: true,
                    ),
                  ),

                  /* Copy Link */
                  InkWell(
                    borderRadius: BorderRadius.circular(5),
                    onTap: () {
                      Navigator.pop(context);
                      SocialShare.copyToClipboard(
                        text: Platform.isIOS
                            ? "Hey! I'm watching ${watchlistcontroler.watchDataList[position].title ?? ""}. Check it out now on ${Constant.appName}! \nhttps://apps.apple.com/us/app/${Constant.appName.toLowerCase()}/${Constant.appPackageName} \n"
                            : "Hey! I'm watching ${watchlistcontroler.watchDataList[position].title ?? ""}. Check it out now on ${Constant.appName}! \nhttps://play.google.com/store/apps/details?id=${Constant.appPackageName} \n",
                      ).then((data) {
                        debugPrint(data);
                        Utils.showSnackbar(
                            context, "success", "link_copied", true);
                      });
                    },
                    child: _buildDialogItems(
                      icon: "ic_link.png",
                      title: "copy_link",
                      isMultilang: true,
                    ),
                  ),

                  /* More */
                  InkWell(
                    borderRadius: BorderRadius.circular(5),
                    onTap: () {
                      Navigator.pop(context);
                      Utils.shareApp(Platform.isIOS
                          ? "Hey! I'm watching ${watchlistcontroler.watchDataList[position].title ?? ""}. Check it out now on ${Constant.appName}! \nhttps://apps.apple.com/us/app/${Constant.appName.toLowerCase()}/${Constant.appPackageName} \n"
                          : "Hey! I'm watching ${watchlistcontroler.watchDataList[position].title ?? ""}. Check it out now on ${Constant.appName}! \nhttps://play.google.com/store/apps/details?id=${Constant.appPackageName} \n");
                    },
                    child: _buildDialogItems(
                      icon: "ic_dots_h.png",
                      title: "more",
                      isMultilang: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDialogItems({
    required String icon,
    required String title,
    required bool isMultilang,
  }) {
    return Container(
      height: Dimens.minHtDialogContent,
      padding: const EdgeInsets.fromLTRB(5, 0, 5, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          MyImage(
            width: Dimens.dialogIconSize,
            height: Dimens.dialogIconSize,
            imagePath: icon,
            fit: BoxFit.contain,
            color: white,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: MyText(
              text: title,
              multilanguage: isMultilang,
              fontsizeNormal: 14,
              fontsizeWeb: 16,
              color: white,
              fontstyle: FontStyle.normal,
              fontweight: FontWeight.w600,
              maxline: 1,
              overflow: TextOverflow.ellipsis,
              textalign: TextAlign.start,
            ),
          ),
        ],
      ),
    );
  }
}
