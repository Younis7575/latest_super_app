import 'package:expandable_text/expandable_text.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/spotify/spotify_controller/notification_controler.dart';
import 'package:fuodz/spotify/widget/myimage.dart';
import 'package:fuodz/spotify/widget/mytext.dart';
import 'package:get/get.dart';
import '../shimmer/shimmerwidget.dart';
import '../utils/color.dart';
import '../utils/dimens.dart';
import '../utils/utils.dart';
import '../widget/mynetworkimg.dart';
import '../widget/nodata.dart';

class Notifications extends StatefulWidget {
  const Notifications({super.key});

  @override
  State<Notifications> createState() => NotificationsState();
}

class NotificationsState extends State<Notifications> {
  late NotificationController notificationcontroler;
  late ScrollController _scrollController;

  @override
  void initState() {
    notificationcontroler = Get.put(NotificationController());
    _fetchData(0);
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
    super.initState();
  }

  _scrollListener() async {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (notificationcontroler.currentPage.value) <
            (notificationcontroler.totalPage.value)) {
      debugPrint("load more====>");
      _fetchData(notificationcontroler.currentPage.value);
    }
  }

  Future<void> _fetchData(int? nextPage) async {
    debugPrint("isMorePage  ======> ${notificationcontroler.isMorePage}");
    debugPrint("currentPage ======> ${notificationcontroler.currentPage}");
    debugPrint("totalPage   ======> ${notificationcontroler.totalPage}");
    debugPrint("nextpage   ======> $nextPage");
    debugPrint("Call MyCourse");
    debugPrint("Pageno:== ${(nextPage ?? 0) + 1}");
    await notificationcontroler.getNotification((nextPage ?? 0) + 1);
  }

  @override
  void dispose() {
    notificationcontroler.clearController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBgColor,
      appBar: AppBar(
        elevation: 0,
        title: MyText(
          multilanguage: true,
          fontsizeNormal: 18,
          fontsizeWeb: 16,
          fontweight: FontWeight.w500,
          color: white,
          text: 'notification',
        ),
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: MyImage(
              imagePath: 'backwith_bg.png',
            ),
          ),
        ),
        centerTitle: false,
        backgroundColor: appBgColor,
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        controller: _scrollController,
        padding: const EdgeInsets.all(15),
        physics: const BouncingScrollPhysics(),
        child: buildNotification(),
      ),
    );
  }

  Widget buildNotification() {
    return Obx(() {
      if (notificationcontroler.loading.value &&
          !notificationcontroler.loadMore.value) {
        return notificationShimmer();
      } else {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            notificationList(),
            if (notificationcontroler.loadMore.value)
              SizedBox(
                height: 50,
                child: Utils.pageLoader(),
              )
            else
              const SizedBox.shrink(),
          ],
        );
      }
    });
  }

  Widget notificationList() {
    if (notificationcontroler.getNotificationModel.value.status == 200) {
      if ((notificationcontroler.notificationList.length) > 0) {
        return Container(
          alignment: Alignment.topCenter,
          width: kIsWeb
              ? MediaQuery.of(context).size.width * 0.4
              : MediaQuery.of(context).size.width,
          child: ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            scrollDirection: Axis.vertical,
            shrinkWrap: true,
            itemCount: notificationcontroler.notificationList.length,
            itemBuilder: (BuildContext ctx, index) {
              return Container(
                width: MediaQuery.of(context).size.width,
                margin: const EdgeInsets.fromLTRB(0, 0, 0, 10),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(width: 1, color: colorAccent),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child:
                          notificationcontroler.notificationList[index].type ==
                                  1
                              ? MyImage(
                                  width: 55,
                                  height: 55,
                                  imagePath: "ic_user.png")
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(50),
                                  child: MyNetworkImage(
                                      imgWidth: 55,
                                      imgHeight: 55,
                                      imageUrl: notificationcontroler
                                          .notificationList[index].userImage
                                          .toString(),
                                      fit: BoxFit.fill),
                                ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          notificationcontroler.notificationList[index].type ==
                                  1
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    MyText(
                                        color: white,
                                        text: notificationcontroler
                                                .notificationList[index].title
                                                ?.toString() ??
                                            "",
                                        fontsizeNormal: Dimens.textDesc,
                                        multilanguage: false,
                                        maxline: 2,
                                        fontsizeWeb: 15,
                                        overflow: TextOverflow.ellipsis,
                                        textalign: TextAlign.left,
                                        fontstyle: FontStyle.normal,
                                        fontweight: FontWeight.w500),
                                    const SizedBox(height: 5),
                                    Container(
                                      width: MediaQuery.of(context).size.width,
                                      constraints:
                                          const BoxConstraints(minHeight: 0),
                                      alignment: Alignment.centerLeft,
                                      child: ExpandableText(
                                        notificationcontroler
                                            .notificationList[index].message
                                            .toString(),
                                        expandText: "Read More",
                                        collapseText: "Read less",
                                        maxLines: 2,
                                        expandOnTextTap: true,
                                        collapseOnTextTap: true,
                                        linkStyle: TextStyle(
                                          fontSize: Dimens.textDesc,
                                          fontStyle: FontStyle.normal,
                                          color: colorAccent,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        style: TextStyle(
                                          fontSize: Dimens.textSmall,
                                          fontStyle: FontStyle.normal,
                                          color: gray,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : MyText(
                                  color: colorAccent,
                                  text: notificationcontroler
                                          .notificationList[index].title
                                          ?.toString() ??
                                      "",
                                  fontsizeNormal: Dimens.textDesc,
                                  multilanguage: false,
                                  maxline: 2,
                                  fontsizeWeb: 15,
                                  overflow: TextOverflow.ellipsis,
                                  textalign: TextAlign.left,
                                  fontstyle: FontStyle.normal,
                                  fontweight: FontWeight.w500),
                          const SizedBox(height: 13),
                          Obx(() {
                            if (notificationcontroler.position == index &&
                                notificationcontroler
                                    .readNotificationLoading.value) {
                              return const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: colorAccent,
                                  strokeWidth: 1,
                                ),
                              );
                            } else {
                              return InkWell(
                                onTap: () async {
                                  await notificationcontroler
                                      .getReadNotification(
                                          index,
                                          (notificationcontroler
                                                  .notificationList[index].id
                                                  ?.toString() ??
                                              "") as int,
                                          true);
                                },
                                child: MyImage(
                                    color: white,
                                    width: 16,
                                    height: 16,
                                    imagePath: "ic_delete.png"),
                              );
                            }
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child:
                          notificationcontroler.notificationList[index].type ==
                                  1
                              ? const SizedBox.shrink()
                              : MyNetworkImage(
                                  imgWidth: 70,
                                  imgHeight: 50,
                                  imageUrl: notificationcontroler
                                      .notificationList[index].contentImage
                                      .toString(),
                                  fit: BoxFit.fill),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      } else {
        return const NoData(title: "nonotification", subTitle: "");
      }
    } else {
      return const NoData(title: "nonotification", subTitle: "");
    }
  }

  Widget notificationShimmer() {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: 5,
      itemBuilder: (BuildContext context, int index) {
        return Container(
          width: MediaQuery.of(context).size.width,
          margin: const EdgeInsets.fromLTRB(0, 0, 0, 10),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(width: 1, color: colorAccent),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const ShimmerWidget.circular(
                  width: 55,
                  height: 55,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ShimmerWidget.roundrectborder(
                      width: 250,
                      height: 8,
                    ),
                    const SizedBox(height: 5),
                    const ShimmerWidget.roundrectborder(
                      width: 250,
                      height: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const ShimmerWidget.roundrectborder(
                width: 250,
                height: 8,
              ),
            ],
          ),
        );
      },
    );
  }
}
