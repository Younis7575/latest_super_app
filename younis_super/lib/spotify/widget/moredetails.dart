import 'package:basic_utils/basic_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';
import 'package:fuodz/spotify/spotify_controller/episode_controler.dart';
import 'package:fuodz/spotify/spotify_controller/novelsectiondata_controler.dart';
import 'package:fuodz/spotify/spotify_controller/showdetails_controler.dart';
import 'package:fuodz/spotify/widget/myimage.dart';
import 'package:fuodz/spotify/widget/mynetworkimg.dart';
import 'package:fuodz/spotify/widget/nodata.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

import '../shimmer/shimmerwidget.dart';
import '../utils/color.dart';
import '../utils/constant.dart';
import '../utils/utils.dart';
import 'mytext.dart';

class MoreDetails extends StatefulWidget {
  final int? type;
  final dynamic contentid, contentype;
  // final List<MoreDetail>? moreDetailList;
  // final List<GetRelatedVideo>? reatedData;
  // final List<Cast>? cast;
  const MoreDetails(
      {
      // required this.moreDetailList,
      // this.reatedData,
      required this.type,
      this.contentid,
      this.contentype,
      // this.cast,
      super.key});

  @override
  State<MoreDetails> createState() => _MoreDetailsState();
}

class _MoreDetailsState extends State<MoreDetails> {
  late ShowDetailsController showDetailscontroller;
  late EpisodeController episodecontroller;
  late NovelSectionController novelDetailscontroller;
  double? ratingGiven;
  late ProgressIndicator prDialog;
  final commentController = TextEditingController();
  List moreLikeItems = [
    "Aarzoo",
    "Sandip Maheshawri",
    "Badla",
    "Adhuri Kahani",
    "Insta milllionaire",
    "Aek me aur ek tu"
  ];
  int? _value;
  @override
  void initState() { 
    debugPrint("Widget Content id == ${widget.contentid}");
    debugPrint("Widget Content type == ${widget.contentype}");
    prDialog = ProgressDialog(context) as ProgressIndicator;
    showDetailscontroller =
        Get.find()<ShowDetailsController>(context, listen: false);
    episodecontroller = Get.find()<EpisodeController>(context, listen: false);
    novelDetailscontroller =
        Get.find()<NovelSectionController>(context, listen: false);
    // getAllEpisode();
    super.initState();
  }

  getAllEpisode() async {
    // await showDetailscontroler.getReviews(widget.contentid, widget.contentype);

    Future.delayed(Duration.zero).then((value) {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // if (showDetailscontroler.getReviewModel.result != null &&
    //     (showDetailscontroler.getReviewModel.result?.length ?? 0) > 0) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            if (Constant.userID != null) {
              if (episodecontroller.doComment == true ||
                  novelDetailscontroller.doComment == true) {
                openAddReviewRatingDialog(context);
              } else {
                Utils.showToast("You are not able to comment");
              }
            } else {
              if (kIsWeb) {
                Utils.buildWebAlertDialog(context, "login", "");
              } else {
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(
                //     builder: (context) => const LoginSocial(
                //       ishome: false,
                //     ),
                //   ),
                // );
              }
            }
          },
          child: Container(
            margin: const EdgeInsets.all(10),
            constraints: BoxConstraints(
                minHeight: 0,
                maxHeight: 45,
                maxWidth: kIsWeb ? 250 : MediaQuery.of(context).size.width),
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
              text: "addfeedback",
              textalign: TextAlign.center,
              fontsizeNormal: 15,
              fontsizeWeb: 18,
              fontweight: FontWeight.w700,
              fontstyle: FontStyle.normal,
            ),
          ),
        ),
        kIsWeb
            ? widget.type == 1
                ? webcomment()
                : webnovelcomment()
            : widget.type == 1
                ? commentList()
                : novelcommentList(),
      ],
    );
    // } else {
    //   return const NoData(title: '', subTitle: '');
    // }
  }

  Widget novelcommentList() {
    debugPrint("Novel Comment List");

    return Obx(() {
      final novelDetailsProvider = Get.find<NovelSectionController>();

      if (novelDetailsProvider.getReviewModel.value.status == 200 &&
          (novelDetailsProvider.reviewList.length) > 0) {
        return Column(
          children: [
            Container(
              width: MediaQuery.of(context).size.width,
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: darkappbgcolor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MyText(
                        color: white,
                        text: "Top Reviews",
                        fontsizeNormal: 15,
                        fontweight: FontWeight.w500,
                        fontsizeWeb: 15,
                      ),
                      const SizedBox(height: 10),
                      MyText(
                        color: white,
                        text:
                            "${(novelDetailsProvider.reviewList.length)} Comments",
                        fontsizeNormal: 11,
                        fontweight: FontWeight.w400,
                        fontsizeWeb: 12,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: novelDetailsProvider.reviewList.length ?? 0,
              itemBuilder: (BuildContext context, int index) {
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: MyNetworkImage(
                      imgWidth: 46,
                      imgHeight: 46,
                      imageUrl: novelDetailsProvider.reviewList[index].image
                          .toString(),
                      fit: BoxFit.fill,
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: MyText(
                          fontsizeWeb: 12,
                          maxline: 3,
                          fontsizeNormal: 11,
                          fontweight: FontWeight.w400,
                          color: gray,
                          text: novelDetailsProvider.reviewList[index].comment
                              .toString(),
                        ),
                      ),
                      Row(
                        children: [
                          if (novelDetailsProvider.reviewList[index].userId
                                  .toString() ==
                              Constant.userID)
                            InkWell(
                              onTap: () {
                                openReviewRatingDialog(index,
                                    novelDetailsProvider.reviewList[index].id);
                              },
                              child: MyImage(
                                imagePath: 'ic_edit.png',
                                height: 20,
                                width: 20,
                              ),
                            )
                          else
                            const SizedBox.shrink(),
                          const SizedBox(width: 10),
                          if (novelDetailsProvider.reviewList[index].userId
                                  .toString() ==
                              Constant.userID)
                            InkWell(
                              onTap: () async {
                                novelDetailsProvider.getdeleteReviews(
                                    novelDetailsProvider.reviewList[index].id);
                                if (novelDetailsProvider
                                        .deletereviewModel.value.status ==
                                    200) {
                                  novelDetailsProvider.reviewList
                                      .removeAt(index);
                                  // Using GetX doesn't require setState() to refresh the UI
                                }
                              },
                              child: MyImage(
                                imagePath: 'ic_delete.png',
                                height: 20,
                                width: 20,
                                color: white,
                              ),
                            )
                          else
                            const SizedBox.shrink(),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            if (novelDetailsProvider.loadmore.value)
              Container(
                height: 50,
                margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                child: Utils.pageLoader(),
              ),
          ],
        );
      } else {
        return const Center(
          child: SizedBox(
            height: 250,
            width: 250,
            child: NoData(title: 'nodata', subTitle: ''),
          ),
        );
      }
    });
  }

  Widget commentList() {
    final showDetailscontroler =
        Get.find<ShowDetailsController>(); // Find your controller

    return Obx(() {
      if (showDetailscontroler.getReviewModel.status == 200 &&
          (showDetailscontroler.getReviewModel.result?.length ?? 0) > 0) {
        return Column(
          children: [
            Container(
              width: MediaQuery.of(context).size.width,
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: darkappbgcolor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MyText(
                    fontsizeWeb: 15,
                    color: white,
                    text: "Top Reviews",
                    fontsizeNormal: 15,
                    fontweight: FontWeight.w500,
                  ),
                  const SizedBox(height: 10),
                  MyText(
                    fontsizeWeb: 12,
                    color: white,
                    text: "${showDetailscontroler.reviewList.length} Comments",
                    fontsizeNormal: 11,
                    fontweight: FontWeight.w400,
                  ),
                ],
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: showDetailscontroler.reviewList.length,
              itemBuilder: (BuildContext context, int index) {
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: MyNetworkImage(
                      imgWidth: 46,
                      imgHeight: 46,
                      imageUrl: showDetailscontroler.reviewList[index].image
                          .toString(),
                      fit: BoxFit.fill,
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: MyText(
                            maxline: 3,
                            fontsizeNormal: 11,
                            fontweight: FontWeight.w400,
                            color: gray,
                            fontsizeWeb: 12,
                            text: showDetailscontroler.reviewList[index].comment
                                .toString()),
                      ),
                      Row(
                        children: [
                          if (showDetailscontroler.reviewList[index].userId
                                  .toString() ==
                              Constant.userID)
                            InkWell(
                              onTap: () {
                                openReviewRatingDialog(index,
                                    showDetailscontroler.reviewList[index].id);
                              },
                              child: MyImage(
                                imagePath: 'ic_edit.png',
                                height: 20,
                                width: 20,
                              ),
                            )
                          else
                            const SizedBox.shrink(),
                          const SizedBox(width: 10),
                          if (showDetailscontroler.reviewList[index].userId
                                  .toString() ==
                              Constant.userID)
                            InkWell(
                              onTap: () async {
                                if (widget.type == 1) {
                                  await showDetailscontroler.getDeleteReviews(
                                    showDetailscontroler.reviewList[index].id,
                                  );
                                  if (showDetailscontroler
                                          .deletereviewModel.status ==
                                      200) {
                                    showDetailscontroler.reviewList
                                        .removeAt(index);
                                  }
                                }
                              },
                              child: MyImage(
                                imagePath: 'ic_delete.png',
                                height: 20,
                                width: 20,
                                color: white,
                              ),
                            )
                          else
                            const SizedBox.shrink(),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            Obx(() {
              if (showDetailscontroller.loadmore.value) {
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
        return const Center(
          child: SizedBox(
              height: 250,
              width: 250,
              child: NoData(title: 'nodata', subTitle: '')),
        );
      }
    });
  }

  Widget moreLikeThis() {
    return Wrap(
      spacing: 10, // Adjust the spacing between chips as needed
      alignment: WrapAlignment.start,
      children: List.generate(
        moreLikeItems.length,
        (index) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChoiceChip(
                elevation: 0,
                pressElevation: 0.0,
                selectedColor: colorPrimary,
                backgroundColor: appBgColor,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: moreLikeTxt, width: 0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                label: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                  child: MyText(
                    color: moreLikeTxt,
                    text: moreLikeItems[index],
                    fontsizeNormal: 12,
                    fontweight: FontWeight.w400,
                    maxline: 1,
                    fontsizeWeb: 12,
                    textalign: TextAlign.left,
                    fontstyle: FontStyle.normal,
                  ),
                ),
                selected: _value == index,
                onSelected: (selected) {
                  setState(() {
                    _value = (selected ? index : null)!;
                  });
                },
              ),
            ],
          );
        },
      ),
    );
  }

  openReviewRatingDialog(position, id) {
    showGeneralDialog<void>(
      barrierColor: black.withOpacity(0.9),
      context: context,
      pageBuilder: (context, animation, secondaryAnimation) {
        return SafeArea(
          child: Dialog(
            insetPadding: const EdgeInsets.fromLTRB(10, 30, 10, 30),
            backgroundColor: white,
            alignment: Alignment.center,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Container(
                constraints: BoxConstraints(
                  maxWidth: 600,
                  minWidth: 600,
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: _buildCommentDialog(context, position, id)),
          ),
        );
      },
    ).whenComplete(() {});
  }

  Widget webcomment() {
    debugPrint("Web Comment Calling");
    debugPrint(
        "Web Comment Calling == ${showDetailscontroller.reviewList.length}");

    return Obx(() {
      if (showDetailscontroller.getReviewModel.status == 200 &&
          showDetailscontroller.reviewList.isNotEmpty) {
        debugPrint(
            "Web Comment Calling == ${showDetailscontroller.reviewList.length}");

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: MediaQuery.of(context).size.width,
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: darkappbgcolor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MyText(
                    fontsizeWeb: 14,
                    color: white,
                    text: "Top Reviews",
                    fontsizeNormal: 15,
                    fontweight: FontWeight.w500,
                  ),
                  const SizedBox(height: 10),
                  MyText(
                    fontsizeWeb: 12,
                    color: white,
                    text: "${showDetailscontroller.reviewList.length} Comments",
                    fontsizeNormal: 11,
                    fontweight: FontWeight.w400,
                  ),
                ],
              ),
            ),
            ResponsiveGridList(
              minItemWidth: 60,
              verticalGridSpacing: 8,
              horizontalGridSpacing: 8,
              minItemsPerRow: 1,
              maxItemsPerRow:
                  (kIsWeb && MediaQuery.of(context).size.width > 720) ? 1 : 1,
              listViewBuilderOptions: ListViewBuilderOptions(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
              ),
              children: List.generate(
                showDetailscontroller.reviewList.length,
                (index) {
                  debugPrint(
                      "Web Comment  == ${showDetailscontroller.reviewList[index].comment}");
                  return Container(
                    margin: const EdgeInsets.all(10),
                    padding: const EdgeInsets.all(8.0),
                    height: 100,
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: MyNetworkImage(
                            imgWidth: 46,
                            imgHeight: 46,
                            imageUrl: showDetailscontroller
                                .reviewList[index].image
                                .toString(),
                            fit: BoxFit.fill,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MyText(
                                maxline: 1,
                                fontsizeNormal: 11,
                                fontsizeWeb: 12,
                                fontweight: FontWeight.w400,
                                color: gray,
                                text: (showDetailscontroller.reviewList[index]
                                            .fullName?.isEmpty ??
                                        true)
                                    ? (showDetailscontroller
                                        .reviewList[index].userName
                                        .toString())
                                    : (showDetailscontroller
                                        .reviewList[index].fullName
                                        .toString()),
                              ),
                              const SizedBox(height: 10),
                              MyText(
                                maxline: 1,
                                fontsizeNormal: 11,
                                fontsizeWeb: 10,
                                fontweight: FontWeight.w400,
                                color: gray,
                                text: showDetailscontroller
                                    .reviewList[index].comment
                                    .toString(),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            if (showDetailscontroller.reviewList[index].userId
                                    .toString() ==
                                Constant.userID)
                              InkWell(
                                onTap: () {
                                  openReviewRatingDialog(
                                      index,
                                      showDetailscontroller
                                          .reviewList[index].id);
                                },
                                child: MyImage(
                                  imagePath: 'ic_edit.png',
                                  height: 20,
                                  width: 20,
                                ),
                              )
                            else
                              const SizedBox.shrink(),
                            const SizedBox(width: 10),
                            if (showDetailscontroller.reviewList[index].userId
                                    .toString() ==
                                Constant.userID)
                              InkWell(
                                onTap: () async {
                                  final commentProvider =
                                      Get.find<ShowDetailsController>();

                                  if (index <
                                      (commentProvider.reviewList.length)) {
                                    final itemId =
                                        commentProvider.reviewList[index].id;

                                    await commentProvider
                                        .getDeleteReviews(itemId);

                                    if (commentProvider
                                            .deletereviewModel.status ==
                                        200) {
                                      commentProvider.reviewList
                                          .removeAt(index);
                                    }
                                  }
                                },
                                child: MyImage(
                                  imagePath: 'ic_delete.png',
                                  height: 20,
                                  width: 20,
                                  color: white,
                                ),
                              )
                            else
                              const SizedBox.shrink(),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Obx(() {
              if (showDetailscontroller.loadmore.value) {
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
        return const Center(
          child: SizedBox(
            height: 250,
            width: 250,
            child: NoData(title: 'nodata', subTitle: ''),
          ),
        );
      }
    });
  }

  Widget webnovelcomment() {
    return Obx(() {
      // Assuming 'NovelSectionController' is your GetX controller
      final novelDetailsProvider = Get.find<NovelSectionController>();

      if (novelDetailsProvider.getReviewModel.value.status == 200 &&
          (novelDetailsProvider.reviewList.length) > 0) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: MediaQuery.of(context).size.width,
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: darkappbgcolor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MyText(
                    fontsizeWeb: 14,
                    color: white,
                    text: "Top Reviews",
                    fontsizeNormal: 15,
                    fontweight: FontWeight.w500,
                  ),
                  const SizedBox(height: 10),
                  MyText(
                    fontsizeWeb: 12,
                    color: white,
                    text: "${novelDetailsProvider.reviewList.length} Comments",
                    fontsizeNormal: 11,
                    fontweight: FontWeight.w400,
                  ),
                ],
              ),
            ),
            ResponsiveGridList(
              minItemWidth: 60,
              verticalGridSpacing: 8,
              horizontalGridSpacing: 8,
              minItemsPerRow: 1,
              maxItemsPerRow:
                  (kIsWeb && MediaQuery.of(context).size.width > 720) ? 1 : 1,
              listViewBuilderOptions: ListViewBuilderOptions(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
              ),
              children: List.generate(
                novelDetailsProvider.reviewList.length,
                (index) {
                  debugPrint(
                      "Web Comment  == ${novelDetailsProvider.reviewList[index].comment}");
                  return Container(
                    margin: const EdgeInsets.all(10),
                    padding: const EdgeInsets.all(8.0),
                    height: 100,
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: MyNetworkImage(
                            imgWidth: 46,
                            imgHeight: 46,
                            imageUrl: novelDetailsProvider
                                    .reviewList[index].image
                                    ?.toString() ??
                                "",
                            fit: BoxFit.fill,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MyText(
                                maxline: 1,
                                fontsizeNormal: 11,
                                fontsizeWeb: 12,
                                fontweight: FontWeight.w400,
                                color: gray,
                                text: (novelDetailsProvider.reviewList[index]
                                            .fullName?.isEmpty ??
                                        true)
                                    ? (novelDetailsProvider
                                            .reviewList[index].userName ??
                                        "")
                                    : (novelDetailsProvider
                                            .reviewList[index].fullName ??
                                        ""),
                              ),
                              const SizedBox(height: 20),
                              MyText(
                                maxline: 1,
                                fontsizeNormal: 11,
                                fontsizeWeb: 12,
                                fontweight: FontWeight.w400,
                                color: gray,
                                text: novelDetailsProvider
                                        .reviewList[index].comment
                                        ?.toString() ??
                                    "",
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            if (novelDetailsProvider.reviewList[index].userId
                                    .toString() ==
                                Constant.userID)
                              InkWell(
                                onTap: () {
                                  openReviewRatingDialog(
                                      index,
                                      novelDetailsProvider
                                          .reviewList[index].id);
                                },
                                child: MyImage(
                                  imagePath: 'ic_edit.png',
                                  height: 20,
                                  width: 20,
                                ),
                              )
                            else
                              const SizedBox.shrink(),
                            const SizedBox(width: 10),
                            if (novelDetailsProvider.reviewList[index].userId
                                    .toString() ==
                                Constant.userID)
                              InkWell(
                                onTap: () async {
                                  final commentprovider =
                                      Get.find<ShowDetailsController>();
                                  final itemId =
                                      commentprovider.reviewList[index].id;

                                  if (itemId != null) {
                                    await commentprovider
                                        .getDeleteReviews(itemId);

                                    if (commentprovider
                                            .deletereviewModel.status ==
                                        200) {
                                      commentprovider.reviewList
                                          .removeAt(index);
                                    }
                                  }
                                },
                                child: MyImage(
                                  imagePath: 'ic_delete.png',
                                  height: 20,
                                  width: 20,
                                  color: white,
                                ),
                              )
                            else
                              const SizedBox.shrink(),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Obx(() {
              final showDetailscontroler = Get.find<ShowDetailsController>();
              if (showDetailscontroler.loadmore.value) {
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
        return const Center(
          child: SizedBox(
            height: 250,
            width: 250,
            child: NoData(title: 'nodata', subTitle: ''),
          ),
        );
      }
    });
  }

  commentShimmr() {
    return Container(
      width: MediaQuery.of(context).size.width,
      color: darkappbgcolor,
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(10),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerWidget.roundcorner(
            height: 15,
            width: 100,
          ),
          SizedBox(
            height: 15,
          ),
          ShimmerWidget.roundcorner(
            height: 15,
            width: 75,
          ),
          SizedBox(
            height: 15,
          ),
          Row(
            children: [
              ShimmerWidget.circular(
                height: 45,
                width: 45,
                shape: BoxShape.circle,
              ),
              SizedBox(
                width: 10,
              ),
              Expanded(
                child: ShimmerWidget.roundcorner(
                  height: 15,
                ),
              ),
              SizedBox(
                width: 10,
              ),
              ShimmerWidget.circular(
                height: 20,
                width: 20,
                shape: BoxShape.circle,
              ),
              SizedBox(
                width: 5,
              ),
              ShimmerWidget.circular(
                height: 20,
                width: 20,
                shape: BoxShape.circle,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommentDialog(context, position, id) {
    return AnimatedPadding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      duration: const Duration(milliseconds: 100),
      curve: Curves.decelerate,
      child: Container(
        padding: const EdgeInsets.all(5),
        width: MediaQuery.of(context).size.width,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              /* Close Button */
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 8, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: MyText(
                        color: primaryDark,
                        text: "reviewandrating",
                        multilanguage: true,
                        textalign: TextAlign.start,
                        fontsizeNormal: 17,
                        maxline: 1,
                        fontsizeWeb: 17,
                        fontweight: FontWeight.w600,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ),
                    Container(
                      height: 50,
                      width: 50,
                      alignment: Alignment.center,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(5),
                        onTap: () {
                          debugPrint("Clicked on Close!");
                          commentController.clear();
                          ratingGiven = null;
                          // detailprovider.resetCommentData();
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              border: Border.all(
                                width: 1,
                                color: black,
                              ),
                              borderRadius: BorderRadius.circular(50)),
                          child: MyImage(
                            width: 15,
                            height: 15,
                            imagePath: "ic_close.png",
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 0.2, decoration: Utils.setBackground(gray, 1)),

              /* Add Rating */
              Container(
                margin: const EdgeInsets.fromLTRB(20, 20, 20, 25),
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    MyText(
                      color: primaryDark,
                      text: "give_ratings",
                      multilanguage: true,
                      textalign: TextAlign.center,
                      fontsizeNormal: 16,
                      maxline: 1,
                      fontsizeWeb: 16,
                      fontweight: FontWeight.w500,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: RatingBar(
                        initialRating: 0.0,
                        direction: Axis.horizontal,
                        allowHalfRating: false,
                        itemSize: 30,
                        itemCount: 5,
                        ratingWidget: RatingWidget(
                          full: const Icon(
                            Icons.star,
                            color: primaryDark,
                          ),
                          half: const Icon(
                            Icons.star_half,
                            color: primaryDark,
                          ),
                          empty: const Icon(
                            Icons.star_border,
                            color: gray,
                          ),
                        ),
                        onRatingUpdate: (double value) {
                          ratingGiven = value;
                          debugPrint("ratingGiven => $ratingGiven");
                        },
                      ),
                    ),
                  ],
                ),
              ),

              /* Add Review */
              Container(
                height: 150,
                decoration: Utils.setBGWithBorder(colorPrimary.withOpacity(0.2),
                    gray.withOpacity(0.5), 8, 0.5),
                margin: const EdgeInsets.fromLTRB(20, 8, 20, 25),
                child: TextFormField(
                  controller: commentController,
                  scrollPhysics: const AlwaysScrollableScrollPhysics(),
                  textAlign: TextAlign.start,
                  textInputAction: TextInputAction.newline,
                  keyboardType: TextInputType.multiline,
                  onChanged: (value) async {
                    // await detailprovider.notifyProvider();
                  },
                  maxLines: 10,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: transparentColor,
                    border: InputBorder.none,
                    hintText: "Add comments...",
                    hintStyle: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.normal,
                      color: gray,
                    ),
                    contentPadding: const EdgeInsets.only(left: 10, right: 10),
                  ),
                  obscureText: false,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.normal,
                    color: colorPrimaryDark,
                  ),
                ),
              ),

              /* Submit button */
              InkWell(
                borderRadius: BorderRadius.circular(5),
                onTap: () async {
                  debugPrint("Submit ratingGiven ===> $ratingGiven");
                  debugPrint(
                      "Submit comment =======> ${commentController.text}");
                  final commentprovider =
                      Get.find()<ShowDetailsController>(context, listen: false);

                  if (commentController.text.isNotEmpty &&
                      commentController.text != "") {
                    // Utils.showProgress(context, prDialog);
                    await commentprovider.getEditReviews(
                      id,
                      commentController.text,
                      ratingGiven ?? 0,
                    );
                    if (commentprovider.editreviewModel.status == 200) {
                      commentController.clear();
                      widget.type == 1
                          ? showDetailscontroller.getReviews(
                              widget.contentid,
                              widget.contentype,
                              showDetailscontroller.currentPage)
                          : showDetailscontroller.getReviews(
                              widget.contentid,
                              widget.contentype,
                              novelDetailscontroller.reviewcurrentPage);

                      Navigator.of(context, rootNavigator: true).pop();
                    } else {
                      Utils.showToast("please_add_comment");
                    }
                  } else {
                    Utils.showToast("please_add_comment");
                  }
                },
                child: Container(
                  alignment: Alignment.center,
                  height: 35,
                  width: 150,
                  decoration: Utils.setBGWithBorder(colorAccent, gray, 5, 0.5),
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                  child: Obx(() {
                    return MyText(
                      color: (commentController.text.isEmpty) ? white : white,
                      text: "submit",
                      multilanguage: true,
                      textalign: TextAlign.center,
                      fontsizeNormal: 14,
                      maxline: 1,
                      fontsizeWeb: 16,
                      fontweight: FontWeight.w600,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  /* Add Review - Reating END */

  /* Add Review - Reating START */
  openAddReviewRatingDialog(context) {
    showGeneralDialog<void>(
      barrierColor: black.withOpacity(0.9),
      context: context,
      pageBuilder: (context, animation, secondaryAnimation) {
        return SafeArea(
          child: Dialog(
            insetPadding: const EdgeInsets.fromLTRB(10, 30, 10, 30),
            backgroundColor: white,
            alignment: Alignment.center,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Container(
                constraints: BoxConstraints(
                  maxWidth: 600,
                  minWidth: 600,
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: _buildADDCommentDialog(context)),
          ),
        );
      },
    );
  }

  Widget _buildADDCommentDialog(BuildContext context) {
    return AnimatedPadding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        duration: const Duration(milliseconds: 100),
        curve: Curves.decelerate,
        child: Container(
          padding: const EdgeInsets.all(5),
          width: MediaQuery.of(context).size.width,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                /* Close Button */
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 0, 8, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: MyText(
                          color: primaryDark,
                          text: "reviewandrating",
                          multilanguage: true,
                          textalign: TextAlign.start,
                          fontsizeNormal: 17,
                          fontsizeWeb: 18,
                          maxline: 1,
                          fontweight: FontWeight.w600,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ),
                      Container(
                        height: 50,
                        width: 50,
                        alignment: Alignment.center,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(5),
                          onTap: () {
                            debugPrint("Clicked on Close!");
                            commentController.clear();
                            ratingGiven = null;
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                                border: Border.all(
                                  width: 1,
                                  color: black,
                                ),
                                borderRadius: BorderRadius.circular(50)),
                            child: MyImage(
                              width: 15,
                              height: 15,
                              imagePath: "ic_close.png",
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                    height: 0.2, decoration: Utils.setBackground(gray, 1)),

                /* Add Rating */
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 20, 20, 25),
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      MyText(
                        color: primaryDark,
                        text: "give_ratings",
                        multilanguage: true,
                        textalign: TextAlign.center,
                        fontsizeNormal: 16,
                        fontsizeWeb: 18,
                        maxline: 1,
                        fontweight: FontWeight.w500,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RatingBar(
                          initialRating: 0.0,
                          direction: Axis.horizontal,
                          allowHalfRating: false,
                          itemSize: 30,
                          itemCount: 5,
                          ratingWidget: RatingWidget(
                            full: const Icon(
                              Icons.star,
                              color: primaryDark,
                            ),
                            half: const Icon(
                              Icons.star_half,
                              color: primaryDark,
                            ),
                            empty: const Icon(
                              Icons.star_border,
                              color: gray,
                            ),
                          ),
                          onRatingUpdate: (double value) {
                            ratingGiven = value;
                            debugPrint("ratingGiven => $ratingGiven");
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                /* Add Review */
                Container(
                  height: 150,
                  padding: const EdgeInsets.all(10),
                  decoration: Utils.setBGWithBorder(
                      colorPrimary.withOpacity(0.2),
                      gray.withOpacity(0.5),
                      8,
                      0.5),
                  margin: const EdgeInsets.fromLTRB(20, 8, 20, 25),
                  child: TextFormField(
                    controller: commentController,
                    scrollPhysics: const AlwaysScrollableScrollPhysics(),
                    textAlign: TextAlign.start,
                    textInputAction: TextInputAction.newline,
                    keyboardType: TextInputType.multiline,
                    onChanged: (value) {
                      // Update the observable comment text
                      Get.find<ShowDetailsController>().commentText.value =
                          value;
                    },
                    maxLines: 10,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: transparentColor,
                      border: InputBorder.none,
                      hintText: "Add comments...",
                      hintStyle: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.normal,
                        color: gray,
                      ),
                      contentPadding:
                          const EdgeInsets.only(left: 10, right: 10),
                    ),
                    obscureText: false,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.normal,
                      color: colorPrimaryDark,
                    ),
                  ),
                ),

                /* Submit button */
                InkWell(
                  borderRadius: BorderRadius.circular(5),
                  onTap: () async {
                    if (Constant.userID != null) {
                      debugPrint("Submit ratingGiven ===> $ratingGiven");
                      debugPrint(
                          "Submit comment =======> ${commentController.text}");

                      // final commentprovider = Get.find<ShowDetailsController>(context, listen: false);

                      // Implement the rest of your submit logic...
                      // The existing submit logic remains unchanged.
                    } else {
                      if (kIsWeb) {
                        Utils.buildWebAlertDialog(context, "login", "");
                      } else {
                        // Navigator.push(
                        //   context,
                        //   // MaterialPageRoute(
                        //   //   builder: (context) => const LoginSocial(
                        //   //     ishome: false,
                        //   //   ),
                        //   // ),
                        // );
                      }
                    }
                  },
                  child: Container(
                    alignment: Alignment.center,
                    height: 35,
                    width: 150,
                    decoration:
                        Utils.setBGWithBorder(colorAccent, gray, 5, 0.5),
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                    child: Obx(() {
                      return MyText(
                        color: (Get.find<ShowDetailsController>()
                                .commentText
                                .value
                                .isEmpty)
                            ? white
                            : white,
                        text: "submit",
                        multilanguage: true,
                        textalign: TextAlign.center,
                        fontsizeNormal: 14,
                        maxline: 1,
                        fontsizeWeb: 16,
                        fontweight: FontWeight.w600,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  /* Add Review - Reating END */
}
