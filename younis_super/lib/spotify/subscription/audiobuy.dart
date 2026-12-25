import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/spotify/pages/musicdetails.dart';

import '../utils/constant.dart';
import 'package:fuodz/spotify/spotify_controller/musicdetail_controler.dart';
import 'package:fuodz/spotify/subscription/allpayment.dart';
import 'package:get/get.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
//import 'package:provider/provider.dart';

import '../pages/audiobookdetails.dart';
import '../spotify_controller/profile_controler.dart';
import '../spotify_controller/subscription_controler.dart';
import '../utils/color.dart';
import '../utils/sharedpre.dart';
import '../utils/utils.dart';
import '../widget/myimage.dart';
import '../widget/mytext.dart';
import 'subscription.dart';

class AudioBuy extends StatefulWidget {
  final dynamic episodeName, coins, contentid, episodeid;
  const AudioBuy(
      {super.key,
      required this.episodeName,
      required this.coins,
      required this.contentid,
      required this.episodeid});

  @override
  State<AudioBuy> createState() => _AudioBuyState();
}

class _AudioBuyState extends State<AudioBuy> {
  // late ProfileController profilecontroler;
  late SubscriptionController subscriptioncontroler;
  late MusicDetailController musicDetailcontroler;
  late ProgressIndicator prDialog;
  String? userName, userEmail, userMobileNo;
  SharedPre sharedPre = SharedPre();

  @override
  void initState() {
    debugPrint(
        "audioPlayer.sequenceState?.currentSource == ${(audioPlayer.sequenceState?.currentSource?.tag as MediaItem?)?.extras?['is_buy']}");
    debugPrint("episodeName == ${widget.episodeName}");
    debugPrint("coins == ${widget.coins}");
    debugPrint("contentid == ${widget.contentid}");
    debugPrint("episodeid == ${widget.episodeid}");
    prDialog = ProgressDialog(context) as ProgressIndicator;

    // profilecontroler = Get.find()<ProfileController>(context, listen: false);
    subscriptioncontroler =
        Get.find()<SubscriptionController>(context, listen: false);
    musicDetailcontroler =
        Get.find()<MusicDetailController>(context, listen: false);

    _getData();
    super.initState();
  }

  Future<void> _getData() async {
    // await profilecontroler.getProfile(context);
    await subscriptioncontroler.getPackages();
    await _getUserData();
    Future.delayed(Duration.zero).then((value) {
      if (!mounted) return;
      setState(() {});
    });
  }

  _getUserData() async {
    userName = await sharedPre.read("username");
    userEmail = await sharedPre.read("useremail");
    userMobileNo = await sharedPre.read("usermobile");
    debugPrint('getUserData userName ==> $userName');
    debugPrint('getUserData userEmail ==> $userEmail');
    debugPrint('getUserData userMobileNo ==> $userMobileNo');
  }

  updateData() {
    (audioPlayer.sequenceState?.currentSource?.tag as MediaItem?)
        ?.extras?['is_buy'] = "1";
    debugPrint(
        "audioPlayer.sequenceState?.currentSource == ${(audioPlayer.sequenceState?.currentSource?.tag as MediaItem?)?.extras?['is_buy']}");
  }

  updateDataDialog({
    required bool isNameReq,
    required bool isEmailReq,
    required bool isMobileReq,
  }) async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final mobileController = TextEditingController();
    if (!mounted) return;
    dynamic result = await showModalBottomSheet<dynamic>(
      constraints: BoxConstraints(
          maxWidth: kIsWeb
              ? MediaQuery.of(context).size.width * 0.4
              : MediaQuery.of(context).size.width),
      context: context,
      backgroundColor: lightBlack,
      isScrollControlled: true,
      isDismissible: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      builder: (BuildContext context) {
        return Wrap(
          children: [
            Utils.dataUpdateDialog(
              context,
              isNameReq: isNameReq,
              isEmailReq: isEmailReq,
              isMobileReq: isMobileReq,
              nameController: nameController,
              emailController: emailController,
              mobileController: mobileController,
              EmailValidator: false,
            ),
          ],
        );
      },
    );
    if (result != null) {
      await _getUserData();
      Future.delayed(Duration.zero).then((value) {
        if (!mounted) return;
        setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              kIsWeb
                  ? InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: MyImage(
                          imagePath: 'backwith_bg.png',
                          height: 40,
                          width: 40,
                        ),
                      ),
                    )
                  : Align(
                      alignment: Alignment.topLeft,
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: MyImage(
                            imagePath: 'backwith_bg.png',
                            height: 40,
                            width: 40,
                          ),
                        ),
                      ),
                    ),
              ClipRRect(
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25)),
                child: MyImage(
                  fit: BoxFit.cover,
                  imagePath: 'coinsBanner.png',
                  height: kIsWeb ? 150 : 120,
                  width: kIsWeb
                      ? MediaQuery.of(context).size.width * 0.3
                      : MediaQuery.of(context).size.width,
                ),
              ),
              Center(
                child: Column(
                  children: [
                    const SizedBox(
                      height: 40,
                    ),
                    const Icon(
                      Icons.lock_open_rounded,
                      color: bottmsheetTextColor,
                      size: 40,
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    MyText(
                      color: white,
                      text: widget.episodeName.toString(),
                      textalign: TextAlign.start,
                      fontsizeNormal: 15,
                      fontsizeWeb: 14,
                      multilanguage: false,
                      fontweight: FontWeight.w600,
                      maxline: 1,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              SizedBox(
                width: kIsWeb
                    ? MediaQuery.of(context).size.width * 0.4
                    : MediaQuery.of(context).size.width,
                child: Obx(() {
                  // Access the SubscriptionController from GetX instance
                  final subscriptionProvider =
                      Get.find<SubscriptionController>();

                  // Check if loading is true in the reactive state
                  if (subscriptionProvider.loading.value) {
                    debugPrint("Shimmer Calling");
                    return Container(); // Display loading state
                  } else {
                    // Check if the status is 200 and the result is not null
                    if (subscriptionProvider.subscriptionModel.value.status ==
                            200 &&
                        subscriptionProvider.subscriptionModel.value.result !=
                            null) {
                      return ListView.builder(
                        scrollDirection: Axis.vertical,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: subscriptionProvider
                            .subscriptionModel.value.result?.length,
                        itemBuilder: (BuildContext context, int index) {
                          return InkWell(
                            onTap: () async {
                              // Check if user details (name, email, mobile) are missing
                              if ((userName ?? "").isEmpty ||
                                  (userEmail ?? "").isEmpty ||
                                  (userMobileNo ?? "").isEmpty) {
                                // Show a dialog to update the missing information
                                await updateDataDialog(
                                  isNameReq: (userName ?? "").isEmpty,
                                  isEmailReq: (userEmail ?? "").isEmpty,
                                  isMobileReq: (userMobileNo ?? "").isEmpty,
                                );
                                return;
                              } else {
                                // Navigate to the payment screen
                                // Navigator.push(
                                //   context,
                                //   MaterialPageRoute(
                                //     builder: (context) {
                                //       return AllPayment(
                                //         payType: 'Package',
                                //         itemId: subscriptionProvider
                                //                 .subscriptionModel
                                //                 .value
                                //                 .result?[index]
                                //                 .id
                                //                 .toString() ??
                                //             '',
                                //         price: subscriptionProvider
                                //                 .subscriptionModel
                                //                 .value
                                //                 .result?[index]
                                //                 .price
                                //                 .toString() ??
                                //             '',
                                //         itemTitle: subscriptionProvider
                                //                 .subscriptionModel
                                //                 .value
                                //                 .result?[index]
                                //                 .name
                                //                 .toString() ??
                                //             '',
                                //         coin: subscriptionProvider
                                //                 .subscriptionModel
                                //                 .value
                                //                 .result?[index]
                                //                 .coin
                                //                 .toString() ??
                                //             "",
                                //         typeId: '',
                                //         videoType: '',
                                //         productPackage: (!kIsWeb)
                                //             ? (Platform.isIOS
                                //                 ? (subscriptionProvider
                                //                         .subscriptionModel
                                //                         .value
                                //                         .result?[index]
                                //                         .iosProductPackage
                                //                         .toString() ??
                                //                     '')
                                //                 : (subscriptionProvider
                                //                         .subscriptionModel
                                //                         .value
                                //                         .result?[index]
                                //                         .androidProductPackage
                                //                         .toString() ??
                                //                     ''))
                                //             : '',
                                //         currency: '',
                                //       );
                                //     },
                                //   ),
                                // );
                              }
                            },
                            child: Card(
                              clipBehavior: Clip.antiAliasWithSaveLayer,
                              elevation: 3,
                              color: subscriptionBG,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Container(
                                color: black1,
                                width: MediaQuery.of(context).size.width,
                                padding:
                                    const EdgeInsets.only(left: 18, right: 18),
                                constraints:
                                    const BoxConstraints(minHeight: 55),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: MyText(
                                        color: white,
                                        text: subscriptionProvider
                                                .subscriptionModel
                                                .value
                                                .result?[index]
                                                .name ??
                                            "",
                                        textalign: TextAlign.start,
                                        fontsizeNormal: 15,
                                        fontsizeWeb: 18,
                                        maxline: 1,
                                        multilanguage: false,
                                        overflow: TextOverflow.ellipsis,
                                        fontweight: FontWeight.w600,
                                        fontstyle: FontStyle.normal,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    MyText(
                                      color: white,
                                      text:
                                          "${Constant.currencySymbol} ${subscriptionProvider.subscriptionModel.value.result?[index].price.toString()} ",
                                      textalign: TextAlign.center,
                                      fontsizeNormal: 14,
                                      fontsizeWeb: 16,
                                      maxline: 1,
                                      multilanguage: false,
                                      overflow: TextOverflow.ellipsis,
                                      fontweight: FontWeight.w500,
                                      fontstyle: FontStyle.normal,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      return const SizedBox
                          .shrink(); // Return an empty widget if conditions not met
                    }
                  }
                }),
              ),
              Container(
                width: kIsWeb
                    ? MediaQuery.of(context).size.width * 0.4
                    : MediaQuery.of(context).size.width,
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.all(10),
                alignment: Alignment.center,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: black1,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          MyText(
                            color: bottmsheetTextColor,
                            text: "Need To Unlock",
                            textalign: TextAlign.start,
                            fontsizeNormal: 15,
                            fontsizeWeb: 14,
                            multilanguage: false,
                            fontweight: FontWeight.w600,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              MyImage(
                                imagePath: 'coin.png',
                                height: 18,
                                width: 18,
                              ),
                              MyText(
                                color: white,
                                text: "${widget.coins.toString()} Coins",
                                textalign: TextAlign.start,
                                fontsizeNormal: 15,
                                fontsizeWeb: 14,
                                multilanguage: false,
                                fontweight: FontWeight.w600,
                                maxline: 1,
                                overflow: TextOverflow.ellipsis,
                                fontstyle: FontStyle.normal,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const VerticalDivider(
                      width: 5,
                      thickness: 1,
                      indent: 15,
                      endIndent: 15,
                      color: white,
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          MyText(
                            color: bottmsheetTextColor,
                            text: "Current Balance",
                            textalign: TextAlign.start,
                            fontsizeNormal: 15,
                            fontsizeWeb: 14,
                            multilanguage: false,
                            fontweight: FontWeight.w600,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              MyImage(
                                imagePath: 'coin.png',
                                height: 18,
                                width: 18,
                              ),
                              MyText(
                                color: white,
                                text:"profile controller commented",
                                    // "${profilecontroler.profileModel.value.result?[0].walletCoin.toString() ?? ""} Coins",
                                textalign: TextAlign.start,
                                fontsizeNormal: 15,
                                fontsizeWeb: 14,
                                multilanguage: false,
                                fontweight: FontWeight.w600,
                                maxline: 1,
                                overflow: TextOverflow.ellipsis,
                                fontstyle: FontStyle.normal,
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(
                width: kIsWeb
                    ? MediaQuery.of(context).size.width * 0.4
                    : MediaQuery.of(context).size.width,
                child: Row(
                  children: [
                    // Expanded(
                    //   child: InkWell(
                    //     onTap: () async {
                    //       if ((profilecontroler.profileModel.value.result?[0]
                    //                   .walletCoin ??
                    //               0) >
                    //           widget.coins) {
                    //         final episodebuyprovider =
                    //             Get.find()<MusicDetailController>(context,
                    //                 listen: false);
                    //         Utils.showProgress(
                    //             context, prDialog as ProgressDialog);
                    //         await episodebuyprovider.getEpisodeBuy(
                    //             1,
                    //             widget.episodeid,
                    //             1,
                    //             widget.contentid,
                    //             widget.coins);
                    //         if (episodebuyprovider.episodeBuyModel.status ==
                    //             200) {
                    //           Utils.showToast("Succesfully Buy");
                    //           if (!context.mounted) return;
                    //           Utils().hideProgress(context);
                    //           setState(() {
                    //             _getData();
                    //           });

                    //           Navigator.push(
                    //             context,
                    //             MaterialPageRoute(
                    //                 builder: (context) => AudioBookDetails(
                    //                     int.parse(widget.contentid), 1)),
                    //             // (Route<dynamic> route) => false,
                    //           );
                    //           updateData();

                    //           // audioPlayer.updateIsBuy(true);
                    //         } else {
                    //           Utils.showToast("Something Went Wrong");
                    //           if (!context.mounted) return;
                    //           Utils().hideProgress(context);
                    //         }
                    //       } else {
                    //         Utils.showToast(
                    //             "Please Add The Coin In Your Account");
                    //       }
                    //     },
                    //     child: Container(
                    //       padding: const EdgeInsets.all(10),
                    //       margin: const EdgeInsets.all(10),
                    //       height: 60,
                    //       alignment: Alignment.center,
                    //       decoration: BoxDecoration(
                    //           color: lightGreen,
                    //           borderRadius: BorderRadius.circular(10)),
                    //       child: MyText(
                    //         color: white,
                    //         text: "buythisepisode",
                    //         textalign: TextAlign.start,
                    //         fontsizeNormal: 14,
                    //         fontsizeWeb: 14,
                    //         multilanguage: true,
                    //         fontweight: FontWeight.w600,
                    //         maxline: 1,
                    //         overflow: TextOverflow.ellipsis,
                    //         fontstyle: FontStyle.normal,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) {
                                return const Subscription();
                              },
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.all(10),
                          height: 60,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: lightGreen,
                              borderRadius: BorderRadius.circular(10)),
                          child: MyText(
                            color: white,
                            text: "getmorecoin",
                            textalign: TextAlign.start,
                            fontsizeNormal: 15,
                            fontsizeWeb: 14,
                            multilanguage: true,
                            fontweight: FontWeight.w600,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
