import 'dart:async';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:fuodz/spotify/utils/dimens.dart';
// import 'package:fuodz/spotify/utils/utils.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:scrollview_observer/scrollview_observer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../model/audiosectionlistmodel.dart';
import '../spotify_controller/audio_sectiondata_controler.dart';

import 'package:fuodz/spotify/model/audiosectionlistmodel.dart' as list;
import 'package:fuodz/spotify/model/sectionbannermodel.dart' as banner;
import 'package:fuodz/spotify/model/genresmodel.dart' as type;
import '../spotify_controller/home_controler.dart';
import '../spotify_controller/profile_controler.dart';
import '../shimmer/shimmerutils.dart';
import '../utils/adhelper.dart';
import '../utils/color.dart';
import '../utils/constant.dart';
import '../utils/sharedpre.dart';
import '../webwidget/commonappbar.dart';
import '../webwidget/footerweb.dart';
import '../widget/myimage.dart';
import '../widget/mynetworkimg.dart';
import '../widget/mytext.dart';
import '../widget/myusernetworkimg.dart';
import '../widget/nodata.dart';
import 'find.dart';
import 'mywallet.dart';
import 'videosbyid.dart';
import 'viewall.dart';

class AudioBooks extends StatefulWidget {
  final String? pageName;
  const AudioBooks({super.key, required this.pageName});

  @override
  State<AudioBooks> createState() => AudioBooksState();
}

class AudioBooksState extends State<AudioBooks> {
  // late ProfileController profilecontroler;
  late AudioSectionController sectioncontroler;
  SharedPre sharedPref = SharedPre();
  // CarouselController carouselController = CarouselController();
  final tabScrollController = ScrollController();
  late ScrollController _scrollController;
  late ListObserverController observerController;
  late HomeController homecontroler;
  int? videoId, videoType, typeId;
  String? currentPage,
      langCatName,
      aboutUsUrl,
      privacyUrl,
      termsConditionUrl,
      refundPolicyUrl,
      mSearchText;

  _onItemTapped(String page) async {
    debugPrint("_onItemTapped -----------------> $page");
    if (page != "") {
      await MusicDetailController(-1);
    }
    setState(() {
      currentPage = page;
    });
  }

  _scrollListener() async {
    if (!_scrollController.hasClients) return;

    // Check if the scroll position is at the bottom
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange) {
      // Ensure both values are not null before comparing
      int currentPage = sectioncontroler.currentPage?.value ?? 0;
      int totalPage = sectioncontroler.totalPage?.value ?? 0;

      if (currentPage < totalPage) {
        sectioncontroler.setLoadMore(true);
        _fetchData(currentPage, 0);
      }
    }
  }

  _fetchData(pageno, position) {
    getTabData(position, homecontroler.genresModel.value.result, pageno + 1);
  }

  @override
  void initState() {
    sectioncontroler = Get.put(AudioSectionController());
    homecontroler = Get.put(HomeController());
    // profilecontroler = Get.put(ProfileController());
    observerController =
        ListObserverController(controller: tabScrollController);
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
    currentPage = widget.pageName ?? "";
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getData(0);
    });
    sectioncontroler.setLoading(true);
    if (!kIsWeb) {
      //  OneSignal.Notifications.addClickListener(_handleNotificationOpened);
    }
  }

  // What to do when the user opens/taps on a notification
  // _handleNotificationOpened(OSNotificationClickEvent result) {
  //   /* id, video_type, type_id */

  //   debugPrint(
  //       "setNotificationOpenedHandler additionalData ===> ${result.notification.additionalData.toString()}");
  //   debugPrint(
  //       "setNotificationOpenedHandler video_id ===> ${result.notification.additionalData?['id']}");
  //   debugPrint(
  //       "setNotificationOpenedHandler upcoming_type ===> ${result.notification.additionalData?['upcoming_type']}");
  //   debugPrint(
  //       "setNotificationOpenedHandler video_type ===> ${result.notification.additionalData?['video_type']}");
  //   debugPrint(
  //       "setNotificationOpenedHandler type_id ===> ${result.notification.additionalData?['type_id']}");

  //   if (result.notification.additionalData?['id'] != null &&
  //       result.notification.additionalData?['upcoming_type'] != null &&
  //       result.notification.additionalData?['video_type'] != null &&
  //       result.notification.additionalData?['type_id'] != null) {
  //     String? videoID =
  //         result.notification.additionalData?['id'].toString() ?? "";
  //     String? upcomingType =
  //         result.notification.additionalData?['upcoming_type'].toString() ?? "";
  //     String? videoType =
  //         result.notification.additionalData?['video_type'].toString() ?? "";
  //     String? typeID =
  //         result.notification.additionalData?['type_id'].toString() ?? "";
  //     debugPrint("videoID =======> $videoID");
  //     debugPrint("upcomingType ==> $upcomingType");
  //     debugPrint("videoType =====> $videoType");
  //     debugPrint("typeID ========> $typeID");

  //     Utils.openDetails(
  //       context: context,
  //       videoId: int.parse(videoID),
  //       videoType: int.parse(videoType),
  //     );
  //   }
  // }

  _getData(pageno) async {
    // profilecontroler.getProfile(context);
    homecontroler.setLoading(true);
    sectioncontroler.setLoading(true);
    await homecontroler.getGenres();

    if (!homecontroler.loadmore.value) {
      if (homecontroler.genresModel.value.status == 200 &&
          homecontroler.genresModel.value.result != null) {
        if ((homecontroler.genresModel.value.result?.length ?? 0) > 0) {
          _fetchData(pageno, 0);
        }
      }
    }
    Future.delayed(Duration.zero).then((value) {
      if (!mounted) return;
      setState(() {});
    });
    // Utils.getCurrencySymbol();
  }

  String formatNumber(int number) {
    return NumberFormat.compact().format(number);
  }

  Future<void> MusicDetailController(int tabPos) async {
    debugPrint("MusicDetailController tabPos ====> $tabPos");
    if (!mounted) return;
    homecontroler.MusicDetailController(tabPos);
    debugPrint(
        "MusicDetailController selectedIndex ====> ${homecontroler.selectedIndex}");
    debugPrint(
        "MusicDetailController lastTabPosition ====> ${sectioncontroler.lastTabPosition}");
    if (sectioncontroler.lastTabPosition == tabPos) {
      return;
    } else {
      sectioncontroler.setTabPosition(tabPos);
    }
  }

  // Future<void> getTabData(
  //     int position, List<type.Result>? sectionTypeList, int pageNo) async {
  //   debugPrint("getTabData position ====> $position");

  //   await MusicDetailController(position);
  //   sectioncontroler.setLoading(true);

  //   // Get the section ID safely, ensuring it's a String
  //   String sectionId = position == 0
  //       ? "0"
  //       : (sectionTypeList?[position - 1].id?.toString() ?? "0");

  //   // Ensure the boolean value is derived correctly
  //   bool isFirstPosition = position == 0;

  //   await sectioncontroler.getSectionBanner(sectionId, isFirstPosition);

  //   await sectioncontroler.getAudioSectionList(
  //       sectionId, isFirstPosition, pageNo);
  // }

  Future<void> setSelectedTab(int tabPos) async {
    debugPrint("setSelectedTab tabPos ====> $tabPos");
    if (!mounted) return;
    await homecontroler.setSelectedTab(tabPos);
    debugPrint(
        "setSelectedTab selectedIndex ====> ${homecontroler.selectedIndex}");
    debugPrint(
        "setSelectedTab lastTabPosition ====> ${sectioncontroler.lastTabPosition}");
    if (sectioncontroler.lastTabPosition == tabPos) {
      return;
    } else {
      sectioncontroler.setTabPosition(tabPos);
    }
  }

  Future<void> getTabData(
      int position, List<type.Result>? sectionTypeList, pageNo) async {
    debugPrint("getTabData position ====> $position");
    await setSelectedTab(position);
    sectioncontroler.setLoading(true);

    // Ensure id is a String, or provide a default value
    String? bannerId = (position == 0
        ? "0"
        : (sectionTypeList?[position - 1].id ?? "defaultId")) as String?;
    String? audioSectionId = (position == 0
        ? "0"
        : (sectionTypeList?[position - 1].id ?? "defaultId")) as String?;

    // Call methods with non-null strings and correct bool value
    await sectioncontroler.getSectionBanner(bannerId!, '1');
    await sectioncontroler.getAudioSectionList(audioSectionId!, '1', pageNo);
  }

  openDetailPage(
    String pageName,
    int videoId,
    int videoType,
  ) async {
    debugPrint("pageName =======> $pageName");
    debugPrint("videoId ========> $videoId");
    debugPrint("videoType ======> $videoType");
    if (pageName != "" && (kIsWeb || Constant.isTV)) {
      await MusicDetailController(-1);
    }
    if (!mounted) return;
    // Utils.openDetails(
    //   context: context,
    //   videoId: videoId,
    //   videoType: videoType,
    // );
  }

  @override
  void dispose() {
    sectioncontroler.clearController();
    _scrollController.dispose();
    homecontroler.selectedIndex = 0.obs;
    super.dispose();
  }

  _scrollToCurrent() {
    debugPrint(
        "selectedIndex ======> ${homecontroler.selectedIndex.toDouble()}");
    observerController.animateTo(
      index: homecontroler.selectedIndex.value,
      curve: Curves.easeInOut,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBgColor,
      body: SafeArea(
        child: (kIsWeb || Constant.isTV)
            ? _webAppBarWithDetails()
            : _mobileAppBarWithDetails(),
      ),
    );
  }

  Widget _mobileAppBarWithDetails() {
    return NestedScrollView(
        physics: const NeverScrollableScrollPhysics(),
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SliverOverlapAbsorber(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
              sliver: SliverAppBar(
                leading: InkWell(
                  onTap: () {
                    if (Constant.userID == null) {
                      // Utils.openLogin(
                      //   context: context,
                      //   isHome: true,
                      //   isReplace: false,
                      // );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8.0, 12, 8, 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      clipBehavior: Clip.antiAlias,
                      // child: Obx(() {
                      //   return MyUserNetworkImage(
                      //     // imageUrl:
                      //     //     profilecontroler.profileModel.value.status == 200
                      //     //         ? profilecontroler
                      //     //                     .profileModel.value.result !=
                      //     //                 null
                      //     //             ? (profilecontroler.profileModel.value
                      //     //                     .result?[0].image ??
                      //     //                 "")
                      //     //             : ""
                      //     //         : "",
                      //     // fit: BoxFit.cover,
                      //     // imgHeight: 46,
                      //     // imgWidth: 46,
                      //   );
                      // }),
                    ),
                  ),
                ),

                actions: [
                  InkWell(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const Find()));
                    },
                    child: Container(
                      margin: const EdgeInsets.all(5),
                      width: 20,
                      child: MyImage(
                        color: white,
                        imagePath: "ic_find.png",
                        height: 46,
                        width: 46,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      // Navigator.push(
                      //     context,
                      //     MaterialPageRoute(
                      //         builder: (context) => const Notifications()));
                    },
                    child: Container(
                      margin: const EdgeInsets.all(5),
                      width: 20,
                      child: MyImage(
                        imagePath: "ic_notification.png",
                        height: 46,
                        width: 46,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      // Navigator.push(
                      //     context,
                      //     MaterialPageRoute(
                      //         builder: (context) => const Setting()));
                    },
                    child: Container(
                      margin: const EdgeInsets.all(5),
                      width: 20,
                      child: MyImage(
                        color: white,
                        imagePath: "ic_setting.png",
                        height: 46,
                        width: 46,
                      ),
                    ),
                  ),
                  InkWell(
                    // onTap: () {
                    //   Navigator.push(
                    //       context,
                    //       MaterialPageRoute(
                    //           builder: (context) => const MyWallet()));
                    // },
                    child: Container(
                      margin: const EdgeInsets.all(5),
                      width: 20,
                      child: MyImage(
                        imagePath: "ic_wallet.png",
                        height: 46,
                        width: 46,
                      ),
                    ),
                  ),
                ],
                automaticallyImplyLeading: false,
                backgroundColor: appBgColor,
                toolbarHeight: 65,
                title: Container(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height,
                  alignment: Alignment.center,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    splashColor: transparentColor,
                    highlightColor: transparentColor,
                    onTap: () async {
                      await _fetchData(0, 0);
                    },
                    child: MyText(
                      multilanguage: true,
                      color: white,
                      text: "audiobook",
                      fontsizeNormal: 15,
                      fontweight: FontWeight.w600,
                    ),
                  ),
                ), // This is the title in the app bar.
                pinned: false,
                expandedHeight: 0,
                forceElevated: innerBoxIsScrolled,
              ),
            ),
          ];
        },
        body: homecontroler.loadmore.value
            ? ShimmerUtils.buildHomeMobileShimmer(context)
            : (homecontroler.genresModel.value.status == 200)
                ? (homecontroler.genresModel.value.result != null ||
                        (homecontroler.genresModel.value.result?.length ?? 0) >
                            0)
                    ? Stack(
                        children: [
                          tabItem(homecontroler.genresModel.value.result),
                        ],
                      )
                    : const NoData(title: 'nodata', subTitle: '')
                : const NoData(title: 'nodata', subTitle: ''));
  }

  Widget _webAppBarWithDetails() {
    if (homecontroler.loadmore.value) {
      return ShimmerUtils.buildHomeMobileShimmer(context);
    } else {
      if (homecontroler.genresModel.value.status == 200) {
        if (homecontroler.genresModel.value.result != null ||
            (homecontroler.genresModel.value.result?.length ?? 0) > 0) {
          return Stack(
            children: [
              tabItem(homecontroler.genresModel.value.result),
              const CommonAppBar(),
            ],
          );
        } else {
          return const SizedBox.shrink();
        }
      } else {
        return const SizedBox.shrink();
      }
    }
  }

  Widget tabTitle(List<type.Result>? sectionTypeList) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (tabScrollController.hasClients) {
        _scrollToCurrent();
      }
    });
    return ListViewObserver(
      controller: observerController,
      child: ListView.separated(
        itemCount: (sectionTypeList?.length ?? 0) + 1,
        shrinkWrap: true,
        controller: tabScrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(13, 2, 13, 0),
        separatorBuilder: (context, index) => const SizedBox(width: 5),
        itemBuilder: (BuildContext context, int index) {
          return Obx(() {
            return InkWell(
              borderRadius: BorderRadius.circular(25),
              onTap: () async {
                debugPrint("index ===========> $index");
                AdHelper.showFullscreenAd(context, Constant.interstialAdType,
                    () async {
                  if (kIsWeb) _onItemTapped("");
                  await _fetchData(0, index);
                });
              },
              child: Container(
                constraints: const BoxConstraints(maxHeight: 35),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 2,
                      color: homecontroler.selectedIndex.value == index
                          ? primaryDark
                          : transparentColor,
                    ),
                  ),
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.fromLTRB(13, 0, 13, 0),
                child: MyText(
                  color: homecontroler.selectedIndex.value == index
                      ? primaryDark
                      : white,
                  multilanguage: false,
                  text: index == 0
                      ? "Home"
                      : index > 0
                          ? (sectionTypeList?[index - 1].name.toString() ?? "")
                          : "",
                  fontsizeNormal: 12,
                  fontweight: FontWeight.w600,
                  fontsizeWeb: 14,
                  maxline: 1,
                  overflow: TextOverflow.ellipsis,
                  textalign: TextAlign.center,
                  fontstyle: FontStyle.normal,
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget author(int? upcomingType, List<Datum>? sectionTypeList) {
    return Container(
      alignment: Alignment.centerLeft,
      height: 160,
      decoration: const BoxDecoration(
        color: darkappbgcolor,
      ),
      child: ListView.separated(
        itemCount: sectionTypeList?.length ?? 0,
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        separatorBuilder: (context, index) => const SizedBox(width: 15),
        itemBuilder: (BuildContext context, int index) {
          return Obx(() {
            return InkWell(
              borderRadius: BorderRadius.circular(25),
              onTap: () async {
                // Navigate to AuthorProfile screen when tapped
                // Navigator.push(
                //     context,
                //     MaterialPageRoute(
                //         builder: (context) => AuthorProfile(
                //             artistID: sectionTypeList?[index].id)));
              },
              child: SizedBox(
                width: 90,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: MyNetworkImage(
                        imageUrl:
                            sectionTypeList?[index].image.toString() ?? "",
                        imgHeight: 80,
                        imgWidth: 80,
                        fit: BoxFit.fill,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    MyText(
                      textalign: TextAlign.center,
                      maxline: 2,
                      color: white,
                      text: sectionTypeList?[index].userName.toString() ?? "",
                      fontsizeNormal: 12,
                      fontweight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget categories(int? upCmingType, List<Datum>? sectionTypeList) {
    return Container(
      height: 130,
      width: MediaQuery.of(context).size.width,
      decoration: const BoxDecoration(
        color: darkappbgcolor,
      ),
      child: ListView.separated(
        itemCount: sectionTypeList?.length ?? 0,
        shrinkWrap: true,
        controller: tabScrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(13, 2, 13, 0),
        separatorBuilder: (context, index) => const SizedBox(width: 5),
        itemBuilder: (BuildContext context, int index) {
          return Obx(() {
            return InkWell(
              borderRadius: BorderRadius.circular(25),
              onTap: () async {
                debugPrint("index ===========> $index");
                AdHelper.showFullscreenAd(context, Constant.interstialAdType,
                    () async {
                  if (kIsWeb) _onItemTapped("");
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return VideosByID(
                          sectionTypeList?[index].id ?? 0,
                          1,
                          sectionTypeList?[index].title ?? "",
                          "ByCategory",
                        );
                      },
                    ),
                  );
                });
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 15.0, bottom: 15),
                child: Card(
                  color: appBgColor,
                  elevation: 10,
                  shadowColor: primaryDark,
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.fromLTRB(13, 0, 13, 0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          height: 50,
                          width: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [white, lightpink],
                            ),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: MyNetworkImage(
                            imageUrl: sectionTypeList?[index]
                                    .portraitImg
                                    .toString() ??
                                "",
                            imgHeight: 30,
                            imgWidth: 22,
                            fit: BoxFit.fill,
                          ),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        MyText(
                          color: white,
                          multilanguage: false,
                          text: (sectionTypeList?[index].name.toString() ?? ""),
                          fontsizeNormal: 12,
                          fontweight: FontWeight.w600,
                          fontsizeWeb: 14,
                          maxline: 1,
                          overflow: TextOverflow.ellipsis,
                          textalign: TextAlign.center,
                          fontstyle: FontStyle.normal,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget tabItem(List<type.Result>? sectionTypeList) {
    return Container(
      width: MediaQuery.of(context).size.width,
      constraints: const BoxConstraints.expand(),
      child: RefreshIndicator(
        backgroundColor: white,
        color: complimentryColor,
        displacement: 80,
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 1500))
              .then((value) async {
            debugPrint(
                "selectedIndex ===========> ${homecontroler.selectedIndex}");
            await _fetchData(0, 0);
          });
        },
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              /* Banner */
              Obx(() {
                if (sectioncontroler.loadingBanner.value) {
                  if ((kIsWeb || Constant.isTV) &&
                      MediaQuery.of(context).size.width > 720) {
                    return ShimmerUtils.bannerWeb(context);
                  } else {
                    return ShimmerUtils.bannerMobile(context);
                  }
                } else {
                  if (sectioncontroler.sectionBannerModel.value.status == 200 &&
                      sectioncontroler.sectionBannerModel.value.result !=
                          null) {
                    if ((kIsWeb || Constant.isTV) &&
                        MediaQuery.of(context).size.width > 720) {
                      return _webHomeBanner(
                          sectioncontroler.sectionBannerModel.value.result);
                    } else {
                      return _mobileHomeBanner(
                          sectioncontroler.sectionBannerModel.value.result);
                    }
                  } else {
                    return const SizedBox.shrink();
                  }
                }
              }),

              /* AdMob Banner */
              // const SizedBox(height: 12.5),
              // Utils.showBannerAd(context),
              // const SizedBox(height: 12.5),

              /* Continue Watching & Remaining Sections */
              Obx(() {
                if (sectioncontroler.loadingSection.value &&
                    sectioncontroler.loadMore == false) {
                  return sectionShimmer();
                } else {
                  if (sectioncontroler.audiosectionListModel.value.status ==
                      200) {
                    return (sectioncontroler.sectionListData?.length ?? 0) > 0
                        ? setSectionByType(
                            sectioncontroler.sectionListData as List<Result>?)
                        : const SizedBox.shrink();
                  } else {
                    return const NoData(title: 'nodata', subTitle: '');
                  }
                }
              }),

              const SizedBox(height: 20),

/* Web Footer */
              kIsWeb ? const FooterWeb() : const SizedBox.shrink(),

              Obx(() {
                if (sectioncontroler.loadMore.value) {
                  return Container(
                    height: 50,
                    margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                    // child: Utils.pageLoader(),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              })
            ],
          ),
        ),
      ),
    );
  }

  /* Section Shimmer */
  Widget sectionShimmer() {
    return Column(
      children: [
        ListView.builder(
          itemCount: 10, // itemCount must be greater than 5
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (BuildContext context, int index) {
            if (index == 1) {
              return ShimmerUtils.setHomeSections(context, "banner_view");
              // return ShimmerUtils.buildHomeMobileShimmer(context);
            } else if (index == 2) {
              return ShimmerUtils.setHomeSections(context, "potrait");
            } else if (index == 3) {
              return ShimmerUtils.setHomeSections(context, "square");
            } else if (index == 4) {
              return ShimmerUtils.setHomeSections(context, "langGen");
            } else if (index == 5) {
              return ShimmerUtils.setHomeSections(context, "grid_landscape");
            } else if (index == 6) {
              return ShimmerUtils.setHomeSections(context, "verticalGrid");
            } else if (index == 7) {
              return ShimmerUtils.setHomeSections(context, "grid_view");
            } else if (index == 8) {
              return ShimmerUtils.setHomeSections(context, "big_square");
            } else if (index == 9) {
              return ShimmerUtils.setHomeSections(context, "small_square");
            } else {
              // return ShimmerUtils.setHomeSections(context, "landscape");
              return const SizedBox.shrink();
            }
          },
        ),
      ],
    );
  }

  Widget _mobileHomeBanner(List<banner.Result>? sectionBannerList) {
    if ((sectionBannerList?.length ?? 0) > 0) {
      return Stack(
        alignment: AlignmentDirectional.bottomCenter,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: Dimens.homeBanner,
            child: CarouselSlider.builder(
              itemCount: (sectionBannerList?.length ?? 0),
              // carouselController: carouselController,
              options: CarouselOptions(
                initialPage: 0,
                height: Dimens.homeBanner,
                enlargeCenterPage: false,
                autoPlay: true,
                autoPlayCurve: Curves.linear,
                enableInfiniteScroll: true,
                autoPlayInterval:
                    Duration(milliseconds: Constant.bannerDuration),
                autoPlayAnimationDuration:
                    Duration(milliseconds: Constant.animationDuration),
                viewportFraction: 1.0,
                onPageChanged: (val, _) async {
                  sectioncontroler.setCurrentBanner(val);
                },
              ),
              itemBuilder:
                  (BuildContext context, int index, int pageViewIndex) {
                return InkWell(
                  focusColor: white,
                  borderRadius: BorderRadius.circular(0),
                  onTap: () {
                    debugPrint("Clicked on index ==> $index");

                    openDetailPage(
                      "showdetail",
                      // : "videodetail",
                      sectionBannerList?[index].id ?? 0,
                      sectionBannerList?[index].contentType ?? 0,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(0.0),
                    child: Stack(
                      alignment: AlignmentDirectional.bottomCenter,
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width,
                          height: Dimens.homeBanner,
                          child: MyNetworkImage(
                            imageUrl:
                                sectionBannerList?[index].landscapeImg ?? "",
                            fit: BoxFit.fill,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(0),
                          width: MediaQuery.of(context).size.width,
                          height: Dimens.homeBanner,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.center,
                              end: Alignment.bottomCenter,
                              colors: [
                                transparentColor,
                                transparentColor,
                                appBgColor,
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 40,
                          child: Row(
                            children: [
                              Container(
                                constraints: const BoxConstraints(
                                  minHeight: 0,
                                  maxHeight: 45,
                                  minWidth: 0,
                                  maxWidth: 120,
                                ),
                                padding: const EdgeInsets.all(10),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: primaryDark,
                                  borderRadius: BorderRadius.circular(5),
                                  shape: BoxShape.rectangle,
                                ),
                                child: MyText(
                                  color: white,
                                  maxline: 1,
                                  overflow: TextOverflow.ellipsis,
                                  multilanguage: true,
                                  text: "playnow",
                                  textalign: TextAlign.center,
                                  fontsizeNormal: 16,
                                  fontsizeWeb: 18,
                                  fontweight: FontWeight.w700,
                                  fontstyle: FontStyle.normal,
                                ),
                              ),
                              const SizedBox(
                                width: 5,
                              ),
                              Container(
                                constraints: const BoxConstraints(
                                  minHeight: 0,
                                  maxHeight: 45,
                                  minWidth: 0,
                                  maxWidth: 130,
                                ),
                                padding: const EdgeInsets.all(8),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: transparentColor,
                                  borderRadius: BorderRadius.circular(5),
                                  shape: BoxShape.rectangle,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    MyImage(
                                      imagePath: "ic_info.png",
                                      height: 12,
                                      width: 12,
                                      color: white,
                                    ),
                                    MyText(
                                      color: white,
                                      maxline: 1,
                                      overflow: TextOverflow.ellipsis,
                                      multilanguage: true,
                                      text: "moreinfo",
                                      textalign: TextAlign.center,
                                      fontsizeNormal: 15,
                                      fontsizeWeb: 18,
                                      fontweight: FontWeight.w700,
                                      fontstyle: FontStyle.normal,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            bottom: 20,
            child: Column(
              children: [
                const SizedBox(
                  height: 20,
                ),
                Obx(() {
                  return AnimatedSmoothIndicator(
                    count: (sectionBannerList?.length ?? 0),
                    activeIndex: sectioncontroler.cBannerIndex.value ?? 0,
                    effect: const ScrollingDotsEffect(
                      spacing: 8,
                      radius: 4,
                      activeDotColor: primaryDark,
                      dotColor: white,
                      dotHeight: 8,
                      dotWidth: 8,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Widget _webHomeBanner(List<banner.Result>? sectionBannerList) {
    if ((sectionBannerList?.length ?? 0) > 0) {
      return SizedBox(
        width: MediaQuery.of(context).size.width,
        height: Dimens.homeWebBanner,
        child: CarouselSlider.builder(
          itemCount: (sectionBannerList?.length ?? 0),
          // carouselController: carouselController,
          options: CarouselOptions(
            initialPage: 0,
            height: Dimens.homeWebBanner,
            enlargeCenterPage: false,
            autoPlay: true,
            autoPlayCurve: Curves.easeInOutQuart,
            enableInfiniteScroll: true,
            autoPlayInterval: Duration(milliseconds: Constant.bannerDuration),
            autoPlayAnimationDuration:
                Duration(milliseconds: Constant.animationDuration),
            viewportFraction: 0.95,
            onPageChanged: (val, _) async {
              sectioncontroler.setCurrentBanner(val);
            },
          ),
          itemBuilder: (BuildContext context, int index, int pageViewIndex) {
            return InkWell(
              focusColor: white,
              borderRadius: BorderRadius.circular(4),
              onTap: () {
                debugPrint("Clicked on index ==> $index");
                openDetailPage(
                  "showdetail",
                  sectionBannerList?[index].id ?? 0,
                  sectionBannerList?[index].contentType ?? 0,
                );
              },
              child: Container(
                padding: const EdgeInsets.fromLTRB(5, 2, 5, 2),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  child: Stack(
                    alignment: AlignmentDirectional.centerEnd,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width *
                            (Dimens.webBannerImgPr),
                        height: Dimens.homeWebBanner,
                        child: MyNetworkImage(
                          imageUrl:
                              sectionBannerList?[index].landscapeImg ?? "",
                          fit: BoxFit.fill,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(0),
                        width: MediaQuery.of(context).size.width,
                        height: Dimens.homeWebBanner,
                        alignment: Alignment.centerLeft,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              lightBlack,
                              lightBlack,
                              lightBlack,
                              lightBlack,
                              transparentColor,
                              transparentColor,
                              transparentColor,
                              transparentColor,
                              transparentColor,
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width,
                        height: Dimens.homeWebBanner,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width *
                                  (1.0 - Dimens.webBannerImgPr),
                              constraints: const BoxConstraints(minHeight: 0),
                              padding:
                                  const EdgeInsets.fromLTRB(35, 50, 55, 35),
                              alignment: Alignment.centerLeft,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MyText(
                                    color: white,
                                    text: sectionBannerList?[index].title ?? "",
                                    textalign: TextAlign.start,
                                    fontsizeNormal: 14,
                                    fontsizeWeb: 25,
                                    fontweight: FontWeight.w700,
                                    multilanguage: false,
                                    maxline: 2,
                                    overflow: TextOverflow.ellipsis,
                                    fontstyle: FontStyle.normal,
                                  ),
                                  const SizedBox(height: 12),
                                  MyText(
                                    color: whiteLight,
                                    text: sectionBannerList?[index]
                                            .categoryName ??
                                        "",
                                    textalign: TextAlign.start,
                                    fontsizeNormal: 14,
                                    fontweight: FontWeight.w600,
                                    fontsizeWeb: 15,
                                    multilanguage: false,
                                    maxline: 2,
                                    overflow: TextOverflow.ellipsis,
                                    fontstyle: FontStyle.normal,
                                  ),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: MyText(
                                      color: whiteLight,
                                      text: sectionBannerList?[index]
                                              .description ??
                                          "",
                                      textalign: TextAlign.start,
                                      fontsizeNormal: 14,
                                      fontweight: FontWeight.w600,
                                      fontsizeWeb: 15,
                                      multilanguage: false,
                                      maxline:
                                          (MediaQuery.of(context).size.width <
                                                  1000)
                                              ? 2
                                              : 5,
                                      overflow: TextOverflow.ellipsis,
                                      fontstyle: FontStyle.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Expanded(child: SizedBox()),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  double getRemainingDataHeight(
      int? length, String? videoType, String? layoutType) {
    // if (videoType == "1" || videoType == "2") {
    if (layoutType == "landscape") {
      return Dimens.heightcontemporyRomance;
    } else if (layoutType == "banner_view") {
      return Dimens.homeBanner;
    } else if (layoutType == "grid_view") {
      return Dimens.heightMiniSeries;
    } else if (layoutType == "list_view") {
      return Dimens.heighttop10Series;
    } else if (layoutType == "details_square") {
      return Dimens.newreleaseContainerheight;
    } else if (layoutType == "big_square") {
      return Dimens.heightbestSellingStries;
    } else if (layoutType == "language") {
      return Dimens.heightLangGen;
    } else if (layoutType == "potrait") {
      return Dimens.newreleaseContainerheight;
    } else if (layoutType == "square") {
      return Dimens.heightSquare;
    } else {
      return Dimens.heightLand;
    }
  }

  Widget setSectionByType(List<list.Result>? sectionList) {
    return ListView.separated(
      separatorBuilder: (context, index) {
        return const SizedBox(height: 15);
      },
      itemCount: sectionList?.length ?? 0,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        if (sectionList?[index].data != null &&
            (sectionList?[index].data?.length ?? 0) > 0) {
          return Container(
            padding: (sectionList?[index].screenLayout ?? "") == "banner_view"
                ? const EdgeInsets.only(top: 0)
                : const EdgeInsets.only(top: 5),
            color: darkappbgcolor,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                (sectionList?[0].screenLayout ?? "") == "banner_view"
                    ? const SizedBox.shrink()
                    : index == 0
                        ? const SizedBox(
                            height: 25,
                          )
                        : const SizedBox.shrink(),
                (sectionList?[index].screenLayout ?? "") == "banner_view"
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: MyText(
                                color: white,
                                text:
                                    sectionList?[index].title.toString() ?? "",
                                textalign: TextAlign.left,
                                fontsizeNormal: 14,
                                fontweight: FontWeight.w600,
                                fontsizeWeb: 16,
                                multilanguage: false,
                                maxline: 1,
                                overflow: TextOverflow.ellipsis,
                                fontstyle: FontStyle.normal,
                              ),
                            ),
                            sectionList?[index].viewAll == 1
                                ? InkWell(
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) => ViewAll(
                                                    screenLayout:
                                                        sectionList?[index]
                                                                .screenLayout
                                                                .toString() ??
                                                            "",
                                                    sectionId:
                                                        sectionList?[index].id
                                                            as int,
                                                    title: sectionList?[index]
                                                            .title
                                                            .toString() ??
                                                        "",
                                                  )));
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          10, 2, 10, 2),
                                      child: MyText(
                                        color: primaryDark,
                                        text: 'seeall',
                                        textalign: TextAlign.center,
                                        fontsizeNormal: 12,
                                        fontweight: FontWeight.w500,
                                        fontsizeWeb: 16,
                                        multilanguage: true,
                                        maxline: 1,
                                        overflow: TextOverflow.ellipsis,
                                        fontstyle: FontStyle.normal,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink()
                          ],
                        ),
                      ),
                SizedBox(
                    height: (sectionList?[index].screenLayout ?? "") ==
                            "banner_view"
                        ? 0
                        : 5),
                setSectionData(sectionList: sectionList, index: index),
              ],
            ),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget setSectionData(
      {required List<list.Result>? sectionList, required int index}) {
    /* video_type =>  1-video,  2-show,  3-language,  4-category */

/* minSeries, top!0series, contemporyRomance,, newRelease,bestSellingStories */

    /* screen_layout =>  landscape, potrait, square */

    if ((sectionList?[index].screenLayout ?? "") == "landscape") {
      return contemporyRomance(1, sectionList?[index].data);
    } else if ((sectionList?[index].screenLayout ?? "") == "list_view") {
      return top10series(1, sectionList?[index].data);
    } else if ((sectionList?[index].screenLayout ?? "") == "grid_view") {
      return miniSeries(1, sectionList?[index].data);
    } else if ((sectionList?[index].screenLayout ?? "") == "square") {
      return square(1, sectionList?[index].data);
    } else if ((sectionList?[index].screenLayout ?? "") == "category") {
      return categories(1, sectionList?[index].data);
    } else if ((sectionList?[index].screenLayout ?? "") == "round") {
      return author(1, sectionList?[index].data);
    } else if ((sectionList?[index].screenLayout ?? "") == "details_square") {
      return newRelease(1, sectionList?[index].data);
    } else if ((sectionList?[index].screenLayout ?? "") == "big_square") {
      return bestSellingStories(1, sectionList?[index].data);
    } else if ((sectionList?[index].screenLayout ?? 0) == "language") {
      return languageLayout(1, sectionList?[index].data);
    } else if ((sectionList?[index].screenLayout ?? "") == "small_square") {
      return continueWatchingSmallSquare(1, sectionList?[index].data);
    } else if ((sectionList?[index].screenLayout ?? "") == "portrait") {
      return portrait(1, sectionList?[index].data);
    } else {
      return landscape(1, sectionList?[index].data);
    }
  }

  Widget landscape(int? upcomingType, List<Datum>? sectionDataList) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: Dimens.heightLand,
      child: ListView.separated(
        itemCount: sectionDataList?.length ?? 0,
        shrinkWrap: true,
        physics:
            const PageScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.only(left: 20, right: 20),
        scrollDirection: Axis.horizontal,
        separatorBuilder: (context, index) => const SizedBox(width: 5),
        itemBuilder: (BuildContext context, int index) {
          return InkWell(
            focusColor: white,
            borderRadius: BorderRadius.circular(4),
            onTap: () {
              debugPrint("Clicked on index ==> $index");

              openDetailPage(
                "showdetail",
                sectionDataList?[index].id ?? 0,
                sectionDataList?[index].contentType ?? 0,
              );
            },
            child: Container(
              width: Dimens.widthLand,
              height: Dimens.heightLand,
              alignment: Alignment.center,
              padding: EdgeInsets.all(Constant.isTV ? 2 : 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                clipBehavior: Clip.antiAliasWithSaveLayer,
                child: MyNetworkImage(
                  imageUrl:
                      sectionDataList?[index].landscapeImg.toString() ?? "",
                  fit: BoxFit.fill,
                  imgHeight: MediaQuery.of(context).size.height,
                  imgWidth: MediaQuery.of(context).size.width,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget continueWatchingSmallSquare(
      int? upcomingType, List<Datum>? continueWatchingList) {
    if ((continueWatchingList?.length ?? 0) > 0) {
      return Container(
        padding: const EdgeInsets.all(5),
        color: darkappbgcolor,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width,
              height: Dimens.heightContiLandList,
              child: ListView.separated(
                itemCount: (continueWatchingList?.length ?? 0),
                shrinkWrap: true,
                padding: const EdgeInsets.only(left: 20, top: 10, right: 20),
                scrollDirection: Axis.horizontal,
                physics: const PageScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics()),
                separatorBuilder: (context, index) => const SizedBox(
                  width: 5,
                ),
                itemBuilder: (BuildContext context, int index) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        alignment: AlignmentDirectional.bottomStart,
                        children: [
                          InkWell(
                            focusColor: white,
                            borderRadius: BorderRadius.circular(4),
                            onTap: () {
                              openDetailPage(
                                "showdetail",
                                continueWatchingList?[index].id ?? 0,
                                continueWatchingList?[index].contentType ?? 0,
                              );
                            },
                            child: Container(
                              width: Dimens.widthContiLand,
                              height: Dimens.heightContiLand,
                              alignment: Alignment.center,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                child: MyNetworkImage(
                                  imageUrl: continueWatchingList?[index]
                                          .landscapeImg ??
                                      "",
                                  fit: BoxFit.fill,
                                  imgHeight: MediaQuery.of(context).size.height,
                                  imgWidth: MediaQuery.of(context).size.width,
                                ),
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding:
                                    const EdgeInsets.only(left: 10, bottom: 8),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () async {},
                                  child: MyImage(
                                    width: 30,
                                    height: 30,
                                    imagePath: "play.png",
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      MyText(
                        color: white,
                        multilanguage: false,
                        text:
                            ((continueWatchingList?[index].title ?? "").isEmpty)
                                ? (continueWatchingList?[index]
                                        .name
                                        .toString() ??
                                    "")
                                : continueWatchingList?[index]
                                        .title
                                        .toString() ??
                                    "",
                        textalign: TextAlign.left,
                        fontsizeNormal: 11,
                        fontweight: FontWeight.w600,
                        fontsizeWeb: 10,
                        maxline: 2,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      MyText(
                        color: gray,
                        multilanguage: false,
                        text:
                            "${formatNumber(continueWatchingList?[index].totalUserPlay ?? 0)} Play",
                        textalign: TextAlign.left,
                        fontsizeNormal: 11,
                        fontweight: FontWeight.w600,
                        fontsizeWeb: 10,
                        maxline: 1,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Widget portrait(int? upcomingType, List<Datum>? sectionDataList) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: Dimens.heightPortCont,
      child: ListView.separated(
        itemCount: sectionDataList?.length ?? 0,
        shrinkWrap: true,
        padding: const EdgeInsets.only(left: 20, right: 20),
        scrollDirection: Axis.horizontal,
        physics:
            const PageScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        separatorBuilder: (context, index) => const SizedBox(width: 5),
        itemBuilder: (BuildContext context, int index) {
          return InkWell(
            focusColor: white,
            borderRadius: BorderRadius.circular(4),
            onTap: () {
              debugPrint("Clicked on index ==> $index");

              openDetailPage(
                "showdetail",
                sectionDataList?[index].id ?? 0,
                sectionDataList?[index].contentType ?? 0,
              );
            },
            child: SizedBox(
              width: Dimens.widthPort,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: Dimens.widthPort,
                    height: Dimens.heightPort,
                    padding: EdgeInsets.all(Constant.isTV ? 2 : 0),
                    alignment: Alignment.center,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      child: MyNetworkImage(
                        imageUrl:
                            sectionDataList?[index].portraitImg.toString() ??
                                "",
                        fit: BoxFit.fill,
                        imgHeight: MediaQuery.of(context).size.height,
                        imgWidth: MediaQuery.of(context).size.width,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  MyText(
                    color: white,
                    text: sectionDataList?[index].title.toString() ?? "",
                    textalign: TextAlign.start,
                    fontsizeNormal: 14,
                    fontweight: FontWeight.w600,
                    fontsizeWeb: 15,
                    multilanguage: false,
                    maxline: 1,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget square(int? upcomingType, List<Datum>? sectionDataList) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: Dimens.heightSquare,
      child: ListView.separated(
        itemCount: sectionDataList?.length ?? 0,
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        physics:
            const PageScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.only(left: 20, right: 20),
        separatorBuilder: (context, index) => const SizedBox(width: 5),
        itemBuilder: (BuildContext context, int index) {
          return InkWell(
            focusColor: white,
            borderRadius: BorderRadius.circular(4),
            onTap: () {
              debugPrint("Clicked on index ==> $index");

              openDetailPage(
                "showdetail",
                sectionDataList?[index].id ?? 0,
                sectionDataList?[index].contentType ?? 0,
              );
            },
            child: Container(
              width: Dimens.widthSquare,
              height: Dimens.heightSquare,
              alignment: Alignment.center,
              padding: EdgeInsets.all(Constant.isTV ? 2 : 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                clipBehavior: Clip.antiAliasWithSaveLayer,
                child: MyNetworkImage(
                  imageUrl:
                      sectionDataList?[index].landscapeImg.toString() ?? "",
                  fit: BoxFit.fill,
                  imgHeight: MediaQuery.of(context).size.height,
                  imgWidth: MediaQuery.of(context).size.width,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget languageLayout(int? typeId, List<Datum>? sectionDataList) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: AlignedGridView.count(
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        crossAxisCount: 2,
        itemCount: (sectionDataList?.length ?? 0) > 6
            ? 6
            : sectionDataList?.length ?? 0,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
        scrollDirection: Axis.vertical,
        itemBuilder: (BuildContext context, int index) {
          return Stack(
            alignment: AlignmentDirectional.bottomStart,
            children: [
              InkWell(
                focusColor: white,
                borderRadius: BorderRadius.circular(4),
                onTap: () {
                  debugPrint("Clicked on index ==> $index");
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return VideosByID(
                          sectionDataList?[index].id ?? 0,
                          typeId ?? 0,
                          sectionDataList?[index].name ?? "",
                          "ByLanguage",
                        );
                      },
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.all(5),
                  width: Dimens.containerWidthLan,
                  height: Dimens.containerHeightLan,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(5)),
                      image: DecorationImage(
                          fit: BoxFit.cover,
                          image: NetworkImage(
                              sectionDataList?[index].image.toString() ?? ""))),
                  padding: EdgeInsets.all(Constant.isTV ? 2 : 4),
                  child: MyText(
                    color: white,
                    text: sectionDataList?[index].name.toString() ?? "",
                    textalign: TextAlign.center,
                    fontsizeNormal: 14,
                    fontweight: FontWeight.w600,
                    fontsizeWeb: 15,
                    multilanguage: false,
                    maxline: 1,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget newRelease(int? upcomingType, List<Datum>? sectionDataList) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: ListView.separated(
        itemCount: (sectionDataList?.length ?? 0) > 3
            ? 3
            : sectionDataList?.length ?? 0,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(left: 20, right: 20),
        scrollDirection: Axis.vertical,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (BuildContext context, int index) {
          return InkWell(
            focusColor: white,
            borderRadius: BorderRadius.circular(4),
            onTap: () {
              debugPrint("Clicked on index ==> $index");

              openDetailPage(
                "showdetail",
                // : "videodetail",
                sectionDataList?[index].id ?? 0,
                sectionDataList?[index].contentType ?? 0,
              );
            },
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  child: MyNetworkImage(
                    imageUrl:
                        sectionDataList?[index].landscapeImg.toString() ?? "",
                    fit: BoxFit.fill,
                    imgHeight: Dimens.newreleaseimgwidth,
                    imgWidth: Dimens.newreleaseimgheight,
                  ),
                ),
                const SizedBox(
                  width: 10,
                ),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MyText(
                      color: white,
                      text: sectionDataList?[index].title.toString() ?? "",
                      textalign: TextAlign.left,
                      fontsizeNormal: 16,
                      fontweight: FontWeight.w600,
                      fontsizeWeb: 15,
                      multilanguage: false,
                      maxline: 1,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Row(
                      children: [
                        MyImage(
                          color: gray,
                          imagePath: "ic_play.png",
                          height: 18,
                          width: 18,
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        MyText(
                          color: gray,
                          text:
                              "${formatNumber(sectionDataList?[index].totalUserPlay ?? 0)} Play",
                          textalign: TextAlign.left,
                          fontsizeNormal: 14,
                          fontweight: FontWeight.w600,
                          fontsizeWeb: 15,
                          multilanguage: false,
                          maxline: 1,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                        const Spacer(),
                        Container(
                          height: 26,
                          width: 67,
                          decoration: const BoxDecoration(
                              color: colorPrimary,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(24))),
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 10,
                              ),
                              MyImage(
                                imagePath: "Star.png",
                                height: 18,
                                width: 18,
                              ),
                              const SizedBox(
                                width: 6,
                              ),
                              Expanded(
                                child: MyText(
                                  color: brown,
                                  text: sectionDataList?[index]
                                          .avgRating
                                          .toString() ??
                                      "",
                                  textalign: TextAlign.left,
                                  fontsizeNormal: 12,
                                  fontweight: FontWeight.w600,
                                  fontsizeWeb: 15,
                                  multilanguage: false,
                                  maxline: 1,
                                  overflow: TextOverflow.ellipsis,
                                  fontstyle: FontStyle.normal,
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    MyText(
                      color: white,
                      text:
                          sectionDataList?[index].description.toString() ?? "",
                      textalign: TextAlign.left,
                      fontsizeNormal: 12,
                      fontweight: FontWeight.w400,
                      fontsizeWeb: 15,
                      multilanguage: false,
                      maxline: 3,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                  ],
                ))
              ],
            ),
          );
        },
      ),
    );
  }

  Widget miniSeries(int? upcomingType, List<Datum>? sectionDataList) {
    return Container(
      color: darkappbgcolor,
      width: MediaQuery.of(context).size.width,
      height: (sectionDataList?.length) == 1
          ? Dimens.heightMiniSeries / 3
          : (sectionDataList?.length) == 2
              ? Dimens.heightMiniSeries / 2
              : Dimens.heightMiniSeries,
      child: AlignedGridView.count(
        crossAxisCount: (sectionDataList?.length ?? 0) > 4
            ? 4
            : (sectionDataList?.length ?? 0),
        itemCount: sectionDataList?.length ?? 0,
        shrinkWrap: true,
        physics:
            const PageScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.only(left: 15, right: 20),
        scrollDirection: Axis.horizontal,
        itemBuilder: (BuildContext context, int index) {
          return InkWell(
            focusColor: white,
            borderRadius: BorderRadius.circular(4),
            onTap: () {
              debugPrint("Clicked on index ==> $index");

              openDetailPage(
                "showdetail",
                sectionDataList?[index].id ?? 0,
                sectionDataList?[index].contentType ?? 0,
              );
            },
            child: Container(
              height: Dimens.containerHeightMiniSeries,
              width: Dimens.containerwidthMiniSeries,
              margin: const EdgeInsets.all(5),
              padding: const EdgeInsets.only(left: 10),
              color: appBgColor,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: MyNetworkImage(
                      imageUrl:
                          sectionDataList?[index].landscapeImg.toString() ?? "",
                      fit: BoxFit.fill,
                      imgHeight: Dimens.imgheightMiniSeries,
                      imgWidth: Dimens.imgwidthMiniSeries,
                    ),
                  ),
                  const SizedBox(
                    width: 20,
                  ),
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MyText(
                        color: white,
                        text: sectionDataList?[index].title.toString() ?? "",
                        textalign: TextAlign.left,
                        fontsizeNormal: 15,
                        fontweight: FontWeight.w600,
                        fontsizeWeb: 15,
                        multilanguage: false,
                        maxline: 1,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        children: [
                          MyImage(
                            imagePath: "play.png",
                            height: 18,
                            width: 18,
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          MyText(
                            color: gray,
                            text:
                                "${formatNumber(sectionDataList?[index].totalUserPlay ?? 0)} Play",
                            textalign: TextAlign.left,
                            fontsizeNormal: 14,
                            fontweight: FontWeight.w600,
                            fontsizeWeb: 15,
                            multilanguage: false,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ],
                      ),
                    ],
                  ))
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget top10series(int? upcomingType, List<Datum>? sectionDataList) {
    return Container(
      color: darkappbgcolor,
      width: MediaQuery.of(context).size.width,
      child: AlignedGridView.count(
        padding: const EdgeInsets.all(15),
        crossAxisCount: 2,
        itemCount:
            (sectionDataList?.length ?? 0) > 10 ? 10 : sectionDataList?.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: Axis.vertical,
        itemBuilder: (BuildContext context, int index) {
          return InkWell(
            focusColor: white,
            borderRadius: BorderRadius.circular(4),
            onTap: () {
              debugPrint("Clicked on index ==> $index");

              openDetailPage(
                "showdetail",
                sectionDataList?[index].id ?? 0,
                sectionDataList?[index].contentType ?? 0,
              );
            },
            child: Container(
              margin: const EdgeInsets.all(10),
              child: Stack(children: [
                RotationTransition(
                  alignment: Alignment.bottomCenter,
                  turns: const AlwaysStoppedAnimation(12 / 360),
                  child: Container(
                    width: Dimens.top10imgwidth,
                    height: MediaQuery.of(context).size.height * 0.17,
                    margin: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: lightappbgcolor,
                      borderRadius: BorderRadius.all(
                        Radius.circular(7),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.center,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      child: MyNetworkImage(
                        imageUrl:
                            sectionDataList?[index].landscapeImg.toString() ??
                                "",
                        fit: BoxFit.fill,
                        imgHeight: Dimens.top10imgHeight,
                        imgWidth: Dimens.top10imgwidth,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 15,
                  top: 10,
                  child: Stack(
                    children: <Widget>[
                      Text(
                        (index + 1).toString(),
                        style: TextStyle(
                          fontSize: 40,
                          foreground: Paint()
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = 6
                            ..color = primaryDark,
                        ),
                      ),
                      Text(
                        (index + 1).toString(),
                        style: const TextStyle(
                          fontSize: 40,
                          color: white,
                        ),
                      ),
                    ],
                  ),
                )
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget contemporyRomance(int? upcomingType, List<Datum>? sectionDataList) {
    return Container(
      color: darkappbgcolor,
      width: MediaQuery.of(context).size.width,
      height: (sectionDataList?.length ?? 0) == 1
          ? Dimens.heightcontemporyRomance / 2
          : Dimens.heightcontemporyRomance,
      child: AlignedGridView.count(
        crossAxisCount: (sectionDataList?.length ?? 0) > 2
            ? 2
            : (sectionDataList?.length ?? 0),
        itemCount: sectionDataList?.length ?? 0,
        shrinkWrap: true,
        physics:
            const PageScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.only(left: 15, right: 20),
        scrollDirection: Axis.horizontal,
        itemBuilder: (BuildContext context, int index) {
          return InkWell(
            focusColor: white,
            borderRadius: BorderRadius.circular(4),
            onTap: () {
              debugPrint("Clicked on index ==> $index");

              openDetailPage(
                "showdetail",
                sectionDataList?[index].id ?? 0,
                sectionDataList?[index].contentType ?? 0,
              );
            },
            child: Container(
              margin: const EdgeInsets.all(10),
              width: Dimens.imgwidthcontempory,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      child: MyNetworkImage(
                        imageUrl:
                            sectionDataList?[index].landscapeImg.toString() ??
                                "",
                        fit: BoxFit.fill,
                        imgHeight: Dimens.imgheightcontempory,
                        imgWidth: Dimens.imgwidthcontempory,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  MyText(
                    color: white,
                    text: sectionDataList?[index].title.toString() ?? "",
                    textalign: TextAlign.left,
                    fontsizeNormal: 15,
                    fontweight: FontWeight.w600,
                    fontsizeWeb: 15,
                    multilanguage: false,
                    maxline: 1,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  MyText(
                    color: primaryDark,
                    text:
                        "${formatNumber(sectionDataList?[index].totalUserPlay ?? 0)} Play",
                    textalign: TextAlign.left,
                    fontsizeNormal: 14,
                    fontweight: FontWeight.w600,
                    fontsizeWeb: 15,
                    multilanguage: false,
                    maxline: 1,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget genresLayout(int? typeId, List<Datum>? sectionDataList) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: Dimens.heightLangGen,
      child: ListView.separated(
        itemCount: sectionDataList?.length ?? 0,
        shrinkWrap: true,
        physics:
            const PageScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.only(left: 20, right: 20),
        scrollDirection: Axis.horizontal,
        separatorBuilder: (context, index) => const SizedBox(width: 5),
        itemBuilder: (BuildContext context, int index) {
          return Stack(
            alignment: AlignmentDirectional.bottomStart,
            children: [
              InkWell(
                focusColor: white,
                borderRadius: BorderRadius.circular(4),
                onTap: () {
                  debugPrint("Clicked on index ==> $index");
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return VideosByID(
                          sectionDataList?[index].id ?? 0,
                          typeId ?? 0,
                          sectionDataList?[index].name ?? "",
                          "ByCategory",
                        );
                      },
                    ),
                  );
                },
                child: Container(
                  width: Dimens.widthLangGen,
                  height: Dimens.heightLangGen,
                  alignment: Alignment.center,
                  padding: EdgeInsets.all(Constant.isTV ? 2 : 0),
                  child: Stack(
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        child: MyNetworkImage(
                          imageUrl:
                              sectionDataList?[index].image.toString() ?? "",
                          fit: BoxFit.fill,
                          imgHeight: MediaQuery.of(context).size.height,
                          imgWidth: MediaQuery.of(context).size.width,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(0),
                        width: MediaQuery.of(context).size.width,
                        height: Dimens.heightLangGen,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.center,
                            end: Alignment.bottomCenter,
                            colors: [
                              transparentColor,
                              transparentColor,
                              appBgColor,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(3),
                child: MyText(
                  color: white,
                  text: sectionDataList?[index].name.toString() ?? "",
                  textalign: TextAlign.center,
                  fontsizeNormal: 14,
                  fontweight: FontWeight.w600,
                  fontsizeWeb: 15,
                  multilanguage: false,
                  maxline: 1,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget bestSellingStories(int? upcomingType, List<Datum>? sectionDataList) {
    return Container(
      color: darkappbgcolor,
      width: MediaQuery.of(context).size.width,
      // height: Dimens.heightbestSellingStries,
      child: AlignedGridView.count(
        crossAxisCount: 2,
        itemCount: (sectionDataList?.length ?? 0) > 4
            ? 4
            : (sectionDataList?.length ?? 0),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(left: 10, right: 10),
        scrollDirection: Axis.vertical,
        itemBuilder: (BuildContext context, int index) {
          return InkWell(
            focusColor: white,
            borderRadius: BorderRadius.circular(4),
            onTap: () {
              debugPrint("Clicked on index ==> $index");

              openDetailPage(
                "showdetail",
                sectionDataList?[index].id ?? 0,
                sectionDataList?[index].contentType ?? 0,
              );
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              width: Dimens.imgwidthcontempory,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10)),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: MyNetworkImage(
                      imageUrl:
                          sectionDataList?[index].landscapeImg.toString() ?? "",
                      fit: BoxFit.fill,
                      imgHeight: Dimens.imgheightbestSellingStories,
                      imgWidth: Dimens.imgwidthbestSellingStories,
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  MyText(
                    color: white,
                    text: sectionDataList?[index].title.toString() ?? "",
                    textalign: TextAlign.left,
                    fontsizeNormal: 14,
                    fontweight: FontWeight.w500,
                    fontsizeWeb: 15,
                    multilanguage: false,
                    maxline: 1,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  MyText(
                    color: gray,
                    text:
                        "${formatNumber(sectionDataList?[index].totalUserPlay ?? 0)} Play",
                    textalign: TextAlign.left,
                    fontsizeNormal: 12,
                    fontweight: FontWeight.w500,
                    fontsizeWeb: 15,
                    multilanguage: false,
                    maxline: 1,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
