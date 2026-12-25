// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:fuodz/spotify/shimmer/shimmerwidget.dart';
// import 'package:fuodz/spotify/utils/dimens.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// //import 'package:provider/provider.dart';
// import 'package:responsive_grid_list/responsive_grid_list.dart';

// import '../spotify_controller/home_controler.dart';
// import '../spotify_controller/profile_controler.dart';
// import '../utils/color.dart';
// import '../utils/constant.dart';
// import '../utils/utils.dart';
// import '../widget/myimage.dart';
// import '../widget/mytext.dart';
// import '../widget/nodata.dart';
// import 'subscription.dart';

// class Wallet extends StatefulWidget {
//   const Wallet({super.key});

//   @override
//   State<Wallet> createState() => _WalletState();
// }

// class _WalletState extends State<Wallet> with TickerProviderStateMixin {
//   /late ProfileController profilecontroler;
//   late HomeController homecontroler;
//   late ScrollController _scrollController;
//   late TabController _controller;

//   controllerEvent() {
//     _controller = TabController(length: 2, vsync: this, initialIndex: 0);
//     _controller.addListener(() {
//       homecontroler.setTabPosition(_controller.index);
//       setState(() {});
//       debugPrint("Selected Index: ${_controller.index}");
//     });
//   }

//   // late WalletProvider walletProvider;
//   @override
//   void initState() {
//     debugPrint("Userid is == ${Constant.userID}");
//     profilecontroler = Get.find()<ProfileController>(context, listen: false);
//     homecontroler = Get.find()<HomeController>(context, listen: false);
//     _scrollController = ScrollController();
//     _scrollController.addListener(_scrollListener);
//     controllerEvent();
//     homecontroler.setLoading(true);
//     getApi();
//     super.initState();
//   }

//   @override
//   void dispose() {
//     homecontroler.clearProvider();
//     _controller.dispose();
//     super.dispose();
//   }

//   String formatDate(String dateString) {
//     DateTime dateTime = DateTime.parse(dateString);
//     String formattedDate = DateFormat('dd-MMM-yyyy').format(dateTime);
//     return formattedDate;
//   }

//   _scrollListener() async {
//     if (!_scrollController.hasClients) return;
//     if (_scrollController.offset >=
//             _scrollController.position.maxScrollExtent &&
//         !_scrollController.position.outOfRange) {
//       if (homecontroler.selectedTab == 0) {
//         if ((homecontroler.transactioncurrentPage.value) <
//             (homecontroler.transactiontotalPage.value)) {
//           homecontroler.setLoadMore(true);
//           await _fetchData((homecontroler.transactioncurrentPage.value));
//         }
//       } else if (homecontroler.selectedTab == 1) {
//         if ((homecontroler.wallettransactioncurrentPage.value) <
//             (homecontroler.wallettransactiontotalPage.value)) {
//           homecontroler.setLoadMore(true);
//           await fetchTransactionData(
//               (homecontroler.wallettransactioncurrentPage.value));
//         }
//       }
//     }
//   }

//   /* Section Data Api */
//   Future<void> _fetchData(int? nextPage) async {
//     await homecontroler.getWalletTransactionList((nextPage ?? 0) + 1);
//     Future.delayed(Duration.zero).then((value) {
//       if (!mounted) return;
//       setState(() {});
//     });
//   }

//   /* Section Data Api */
//   Future<void> fetchTransactionData(int? nextPage) async {
//     await homecontroler.getTransactionList((nextPage ?? 0) + 1);
//     Future.delayed(Duration.zero).then((value) {
//       if (!mounted) return;
//       setState(() {});
//     });
//   }

//   getApi() async {
//     await profilecontroler.getProfile(context);
//     _fetchData(0);
//     fetchTransactionData(0);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       backgroundColor: appBgColor,
//       appBar: Utils.myAppBarWithBack(
//           context, "Wallet", kIsWeb ? false : true, false),
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // mycoins(),
//           const Divider(
//             color: gray,
//             thickness: 1,
//           ),
//           Expanded(
//               child: homecontroler.walletloading.value
//                   ? kIsWeb
//                       ? webCoinPacksShimmer()
//                       : coinPacksShimmer()
//                   : kIsWeb
//                       ? webBuildTabs()
//                       : _buildTabs())
//         ],
//       ),
//     );
//   }

//   Widget _buildTabs() {
//     return SingleChildScrollView(
//       controller: _scrollController,
//       child: Column(
//         children: [
//           TabBar(
//             controller: _controller,
//             labelPadding: const EdgeInsets.all(5),
//             unselectedLabelColor: white,
//             indicatorColor: primaryDark,
//             labelColor: primaryDark,
//             tabs: [
//               MyText(
//                 fontsizeWeb: 11,
//                 color: primaryDark,
//                 text: "Usage History",
//                 fontsizeNormal: 13,
//               ),
//               MyText(
//                 fontsizeWeb: 11,
//                 color: primaryDark,
//                 text: "Purchase History",
//                 fontsizeNormal: 13,
//               ),
//             ],
//           ),
//           _tabbarview(),
//         ],
//       ),
//     );
//   }

//   Widget webBuildTabs() {
//     return SingleChildScrollView(
//       controller: _scrollController,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 400,
//             child: TabBar(
//               controller: _controller,
//               labelPadding: const EdgeInsets.all(5),
//               unselectedLabelColor: white,
//               indicatorColor: primaryDark,
//               labelColor: primaryDark,
//               tabs: [
//                 MyText(
//                   fontsizeWeb: 11,
//                   color: primaryDark,
//                   text: "Usage History",
//                   fontsizeNormal: 13,
//                 ),
//                 MyText(
//                   fontsizeWeb: 11,
//                   color: primaryDark,
//                   text: "Purchase History",
//                   fontsizeNormal: 13,
//                 ),
//               ],
//             ),
//           ),
//           _tabbarview(),
//         ],
//       ),
//     );
//   }

//   Widget _tabbarview() {
//     switch (homecontroler.selectedTab) {
//       case 0:
//         return kIsWeb ? webCoinPacks() : coinPacks();
//       case 1:
//         return kIsWeb ? webTransactionList() : transactionList();

//       default:
//         return kIsWeb ? webCoinPacks() : coinPacks();
//     }
//   }

//   Widget coinPacksShimmer() {
//     return ListView.separated(
//       padding: const EdgeInsets.all(15),
//       itemCount: 3,
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       separatorBuilder: (BuildContext context, int index) {
//         return const SizedBox(
//           height: 10,
//         );
//       },
//       itemBuilder: (BuildContext context, int index) {
//         return Container(
//           padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
//           alignment: Alignment.centerLeft,
//           height: Dimens.coinPacksContHeight,
//           width: MediaQuery.of(context).size.width,
//           decoration: BoxDecoration(
//               color: darkappbgcolor,
//               border: Border.all(
//                 width: 0.2,
//                 color: white,
//               ),
//               borderRadius: BorderRadius.circular(5)),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Container(
//                       alignment: Alignment.centerLeft,
//                       height: 22,
//                       padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
//                       decoration: BoxDecoration(
//                           // color: colorPrimary,
//                           borderRadius: BorderRadius.circular(5)),
//                       child: const ShimmerWidget.roundcorner(
//                         height: 15,
//                         width: 80,
//                       ),
//                     ),
//                     Row(
//                       children: [
//                         ShimmerWidget.circular(
//                           height: Dimens.coinImgHeight,
//                           width: Dimens.coinImgWidth,
//                           shape: BoxShape.circle,
//                         ),
//                         const SizedBox(
//                           width: 5,
//                         ),
//                         const ShimmerWidget.roundcorner(
//                           height: 20,
//                           width: 80,
//                         ),
//                         const SizedBox(
//                           width: 3,
//                         ),
//                         const ShimmerWidget.roundcorner(
//                           height: 20,
//                           width: 60,
//                         ),
//                       ],
//                     )
//                   ],
//                 ),
//               ),
//               const SizedBox(
//                 width: 8,
//               ),
//               Container(
//                 alignment: Alignment.center,
//                 height: Dimens.coinPriceContHeight,
//                 width: Dimens.coinPriceContWidth,
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(colors: coinPrice.colors),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const ShimmerWidget.roundcorner(
//                   height: 20,
//                   width: 35,
//                 ),
//               )
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget webCoinPacksShimmer() {
//     return ResponsiveGridList(
//       minItemWidth: 500,
//       minItemsPerRow: 1,
//       maxItemsPerRow: 2,
//       horizontalGridSpacing: 10,
//       verticalGridSpacing: 10,
//       listViewBuilderOptions: ListViewBuilderOptions(
//         scrollDirection: Axis.vertical,
//         shrinkWrap: true,
//         physics: const NeverScrollableScrollPhysics(),
//       ),
//       children: List.generate(
//         3,
//         (index) {
//           return Container(
//             padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
//             alignment: Alignment.centerLeft,
//             height: Dimens.coinPacksContHeight,
//             width: MediaQuery.of(context).size.width,
//             decoration: BoxDecoration(
//                 color: darkappbgcolor,
//                 border: Border.all(
//                   width: 0.2,
//                   color: white,
//                 ),
//                 borderRadius: BorderRadius.circular(5)),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Container(
//                         alignment: Alignment.centerLeft,
//                         height: 22,
//                         padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
//                         decoration: BoxDecoration(
//                             // color: colorPrimary,
//                             borderRadius: BorderRadius.circular(5)),
//                         child: const ShimmerWidget.roundcorner(
//                           height: 15,
//                           width: 80,
//                         ),
//                       ),
//                       Row(
//                         children: [
//                           ShimmerWidget.circular(
//                             height: Dimens.coinImgHeight,
//                             width: Dimens.coinImgWidth,
//                             shape: BoxShape.circle,
//                           ),
//                           const SizedBox(
//                             width: 5,
//                           ),
//                           const ShimmerWidget.roundcorner(
//                             height: 20,
//                             width: 80,
//                           ),
//                           const SizedBox(
//                             width: 3,
//                           ),
//                           const ShimmerWidget.roundcorner(
//                             height: 20,
//                             width: 60,
//                           ),
//                         ],
//                       )
//                     ],
//                   ),
//                 ),
//                 const SizedBox(
//                   width: 8,
//                 ),
//                 Container(
//                   alignment: Alignment.center,
//                   height: Dimens.coinPriceContHeight,
//                   width: Dimens.coinPriceContWidth,
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(colors: coinPrice.colors),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: const ShimmerWidget.roundcorner(
//                     height: 20,
//                     width: 35,
//                   ),
//                 )
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget coinPacks() {
//     final homeController = Get.find<HomeController>();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Obx(() {
//           // Check the status and wallet transaction list
//           if (homeController.transactionListModel.value.status == 200 &&
//               (homeController.walletTransactionlist.length ?? 0) > 0) {
//             return ListView.separated(
//               padding: const EdgeInsets.all(15),
//               itemCount: homeController.walletTransactionlist.length ?? 0,
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               separatorBuilder: (BuildContext context, int index) {
//                 return const SizedBox(
//                   height: 10,
//                 );
//               },
//               itemBuilder: (BuildContext context, int index) {
//                 return Container(
//                   padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
//                   alignment: Alignment.center,
//                   height: Dimens.coinPacksContHeight,
//                   width: MediaQuery.of(context).size.width,
//                   decoration: BoxDecoration(
//                       color: darkappbgcolor,
//                       border: Border.all(
//                         width: 0.2,
//                         color: white,
//                       ),
//                       borderRadius: BorderRadius.circular(5)),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Container(
//                               alignment: Alignment.center,
//                               height: 22,
//                               padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
//                               decoration: BoxDecoration(
//                                   color: colorPrimary,
//                                   borderRadius: BorderRadius.circular(5)),
//                               child: Row(
//                                 children: [
//                                   MyText(
//                                     color: black,
//                                     multilanguage: false,
//                                     text: homeController
//                                                 .walletTransactionlist[index]
//                                                 .contentType ==
//                                             1
//                                         ? (homeController
//                                                     .walletTransactionlist[
//                                                         index]
//                                                     .audiobookType) ==
//                                                 1
//                                             ? "Audio --"
//                                             : "Video --"
//                                         : "Novel --",
//                                     fontsizeNormal: 12,
//                                     fontweight: FontWeight.w500,
//                                     fontsizeWeb: 10,
//                                   ),
//                                   Expanded(
//                                     child: MyText(
//                                       color: black,
//                                       text: homeController
//                                           .walletTransactionlist[index]
//                                           .episodeName
//                                           .toString(),
//                                       fontsizeNormal: 10,
//                                       fontsizeWeb: 10,
//                                       fontweight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             MyText(
//                               fontsizeWeb: 10,
//                               color: colorPrimary,
//                               multilanguage: false,
//                               text:
//                                   "-- ${formatDate(homeController.walletTransactionlist[index].createdAt.toString() ?? "")}",
//                               fontsizeNormal: 12,
//                               fontweight: FontWeight.w500,
//                             )
//                           ],
//                         ),
//                       ),
//                       const SizedBox(
//                         width: 8,
//                       ),
//                       Container(
//                           padding: const EdgeInsets.fromLTRB(3, 0, 3, 0),
//                           alignment: Alignment.center,
//                           height: Dimens.coinPriceContHeight,
//                           width: Dimens.coinPriceContWidth,
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(colors: coinPrice.colors),
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               MyImage(
//                                 imagePath: "coin.png",
//                                 height: Dimens.coinImgHeight,
//                                 width: Dimens.coinImgWidth,
//                               ),
//                               const SizedBox(
//                                 width: 5,
//                               ),
//                               MyText(
//                                 fontsizeWeb: 12,
//                                 color: white,
//                                 multilanguage: false,
//                                 text: homeController
//                                         .walletTransactionlist[index].coin
//                                         .toString() ??
//                                     "",
//                                 fontsizeNormal: 14,
//                                 fontweight: FontWeight.w600,
//                               ),
//                             ],
//                           ))
//                     ],
//                   ),
//                 );
//               },
//             );
//           } else {
//             return const NoData(title: 'nodata', subTitle: '');
//           }
//         }),
//         Obx(() {
//           // Check for load more
//           if (homeController.loadmore.value) {
//             return Container(
//               height: 50,
//               margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
//               child: Utils.pageLoader(),
//             );
//           } else {
//             return const SizedBox.shrink();
//           }
//         }),
//       ],
//     );
//   }

//   Widget webCoinPacks() {
//     final HomeController transactionProvider = Get.find<HomeController>();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Obx(() {
//           if (transactionProvider.transactionListModel.value.status == 200 &&
//               (transactionProvider.walletTransactionlist.length ?? 0) > 0) {
//             return ResponsiveGridList(
//               minItemWidth: 500,
//               minItemsPerRow: 1,
//               maxItemsPerRow: 2,
//               horizontalGridSpacing: 10,
//               verticalGridSpacing: 10,
//               listViewBuilderOptions: ListViewBuilderOptions(
//                 scrollDirection: Axis.vertical,
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//               ),
//               children: List.generate(
//                 transactionProvider.walletTransactionlist.length ?? 0,
//                 (index) {
//                   return Container(
//                     padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
//                     alignment: Alignment.center,
//                     height: Dimens.coinPacksContHeight,
//                     width: MediaQuery.of(context).size.width,
//                     decoration: BoxDecoration(
//                       color: darkappbgcolor,
//                       border: Border.all(
//                         width: 0.2,
//                         color: white,
//                       ),
//                       borderRadius: BorderRadius.circular(5),
//                     ),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Container(
//                                 alignment: Alignment.center,
//                                 height: 22,
//                                 padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
//                                 decoration: BoxDecoration(
//                                     color: colorPrimary,
//                                     borderRadius: BorderRadius.circular(5)),
//                                 child: Row(
//                                   children: [
//                                     MyText(
//                                       color: black,
//                                       multilanguage: false,
//                                       text: transactionProvider
//                                                   .walletTransactionlist[index]
//                                                   .contentType ==
//                                               1
//                                           ? (transactionProvider
//                                                       .walletTransactionlist[
//                                                           index]
//                                                       .audiobookType) ==
//                                                   1
//                                               ? "Audio --"
//                                               : "Video --"
//                                           : "Novel --",
//                                       fontsizeNormal: 12,
//                                       fontweight: FontWeight.w500,
//                                       fontsizeWeb: 10,
//                                     ),
//                                     Expanded(
//                                       child: MyText(
//                                         color: black,
//                                         text: transactionProvider
//                                                 .walletTransactionlist[index]
//                                                 .episodeName
//                                                 .toString() ??
//                                             "",
//                                         fontsizeNormal: 10,
//                                         fontsizeWeb: 10,
//                                         fontweight: FontWeight.w600,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               MyText(
//                                 fontsizeWeb: 10,
//                                 color: colorPrimary,
//                                 multilanguage: false,
//                                 text:
//                                     "-- ${formatDate(transactionProvider.walletTransactionlist[index].createdAt.toString() ?? "")}",
//                                 fontsizeNormal: 12,
//                                 fontweight: FontWeight.w500,
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(
//                           width: 8,
//                         ),
//                         Container(
//                           padding: const EdgeInsets.fromLTRB(3, 0, 3, 0),
//                           alignment: Alignment.center,
//                           height: Dimens.coinPriceContHeight,
//                           width: Dimens.coinPriceContWidth,
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(colors: coinPrice.colors),
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               MyImage(
//                                 imagePath: "coin.png",
//                                 height: Dimens.coinImgHeight,
//                                 width: Dimens.coinImgWidth,
//                               ),
//                               const SizedBox(
//                                 width: 5,
//                               ),
//                               MyText(
//                                 fontsizeWeb: 12,
//                                 color: white,
//                                 multilanguage: false,
//                                 text: transactionProvider
//                                         .walletTransactionlist[index].coin
//                                         .toString() ??
//                                     "",
//                                 fontsizeNormal: 14,
//                                 fontweight: FontWeight.w600,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             );
//           } else {
//             return const NoData(title: 'nodata', subTitle: '');
//           }
//         }),
//         Obx(() {
//           if (transactionProvider.loadmore.value) {
//             return Container(
//               height: 50,
//               margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
//               child: Utils.pageLoader(),
//             );
//           } else {
//             return const SizedBox.shrink();
//           }
//         }),
//       ],
//     );
//   }

//   // Widget mycoins() {
//   //   // final ProfileController profileController = Get.find<ProfileController>();

//   //   // return Obx(() {
//   //   //   // if (profileController.loading.value) {
//   //   //   //   return profileShimmer();
//   //   //   // } else {
//   //   //   //   if (profileController.profileModel.value.status == 200 &&
//   //   //   //       (profileController.profileModel.value.result?.length ?? 0) > 0) {
//   //   //   //     return kIsWeb ? webCoinsDetails() : coinsDetails();
//   //   //   //   } else {
//   //   //   //     return const SizedBox.shrink();
//   //   //   //   }
//   //   //   // }
//   //   // }
//   //   // );
//   // }

//   Widget coinsDetails() {
//     return Container(
//       margin: const EdgeInsets.all(10),
//       padding: const EdgeInsets.all(10),
//       width: MediaQuery.of(context).size.width,
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     MyImage(
//                       imagePath: "coin.png",
//                       height: 25,
//                       width: 25,
//                     ),
//                     const SizedBox(
//                       width: 10,
//                     ),
//                     MyText(
//                       fontsizeWeb: 18,
//                       color: white,
//                       text:
//                           "${profilecontroler.profileModel.value.result?[0].walletCoin.toString() ?? ""} Coins ",
//                       fontsizeNormal: 22,
//                       fontweight: FontWeight.w600,
//                     ),
//                   ],
//                 ),
//                 const SizedBox(
//                   height: 10,
//                 ),
//                 MyText(
//                   fontsizeWeb: 12,
//                   multilanguage: true,
//                   color: white,
//                   text: "current_balance",
//                   fontsizeNormal: 15,
//                   fontweight: FontWeight.w400,
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(
//             height: 20,
//           ),
//           InkWell(
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) {
//                     return const Subscription();
//                   },
//                 ),
//               );
//             },
//             child: Container(
//               height: 50,
//               alignment: Alignment.center,
//               padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
//               decoration: const BoxDecoration(
//                   color: white,
//                   borderRadius: BorderRadius.all(Radius.circular(10))),
//               child: MyText(
//                 fontsizeWeb: 13,
//                 color: colorPrimaryDark,
//                 text: "Add Coins",
//                 fontsizeNormal: 16,
//                 fontweight: FontWeight.w600,
//               ),
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   Widget webCoinsDetails() {
//     return Container(
//       margin: const EdgeInsets.all(10),
//       padding: const EdgeInsets.all(10),
//       width: MediaQuery.of(context).size.width,
//       child: Row(
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   MyImage(
//                     imagePath: "coin.png",
//                     height: 25,
//                     width: 25,
//                   ),
//                   const SizedBox(
//                     width: 10,
//                   ),
//                   MyText(
//                     fontsizeWeb: 18,
//                     color: white,
//                     text:
//                         "${profilecontroler.profileModel.value.result?[0].walletCoin.toString() ?? ""} Coins ",
//                     fontsizeNormal: 22,
//                     fontweight: FontWeight.w600,
//                   ),
//                 ],
//               ),
//               const SizedBox(
//                 height: 10,
//               ),
//               MyText(
//                 fontsizeWeb: 12,
//                 multilanguage: true,
//                 color: white,
//                 text: "current_balance",
//                 fontsizeNormal: 15,
//                 fontweight: FontWeight.w400,
//               ),
//             ],
//           ),
//           const SizedBox(
//             width: 50,
//           ),
//           InkWell(
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) {
//                     return const Subscription();
//                   },
//                 ),
//               );
//             },
//             child: Container(
//               height: 50,
//               alignment: Alignment.center,
//               padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
//               decoration: const BoxDecoration(
//                   color: white,
//                   borderRadius: BorderRadius.all(Radius.circular(10))),
//               child: MyText(
//                 fontsizeWeb: 13,
//                 color: colorPrimaryDark,
//                 text: "Add Coins",
//                 fontsizeNormal: 16,
//                 fontweight: FontWeight.w600,
//               ),
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   Widget title() {
//     return Padding(
//       padding: const EdgeInsets.all(20.0),
//       child: MyText(
//         fontsizeWeb: 16,
//         color: white,
//         text: "Usage History ",
//         fontsizeNormal: 22,
//         fontweight: FontWeight.w600,
//       ),
//     );
//   }

//   Widget profileShimmer() {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.end,
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         Container(
//           margin: const EdgeInsets.all(20.0),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: const ShimmerWidget.roundcorner(
//             height: 50,
//             width: 400,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget transactionList() {
//     final HomeController transactionProvider = Get.find<HomeController>();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Obx(() {
//           if (transactionProvider.wallettransactionListModel.value.status ==
//                   200 &&
//               (transactionProvider.transactionlist.length) > 0) {
//             return ListView.separated(
//               padding: const EdgeInsets.all(15),
//               itemCount: transactionProvider.transactionlist.length,
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               separatorBuilder: (BuildContext context, int index) {
//                 return const SizedBox(
//                   height: 10,
//                 );
//               },
//               itemBuilder: (BuildContext context, int index) {
//                 return Container(
//                   padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
//                   alignment: Alignment.center,
//                   height: Dimens.coinPacksContHeight,
//                   width: MediaQuery.of(context).size.width,
//                   decoration: BoxDecoration(
//                     color: darkappbgcolor,
//                     border: Border.all(
//                       width: 0.2,
//                       color: white,
//                     ),
//                     borderRadius: BorderRadius.circular(5),
//                   ),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Container(
//                               alignment: Alignment.center,
//                               height: 22,
//                               padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
//                               decoration: BoxDecoration(
//                                   color: colorPrimary,
//                                   borderRadius: BorderRadius.circular(5)),
//                               child: MyText(
//                                 fontsizeWeb: 10,
//                                 color: black,
//                                 text: transactionProvider
//                                         .transactionlist[index].packageName
//                                         .toString() ??
//                                     "",
//                                 fontsizeNormal: 10,
//                                 fontweight: FontWeight.w600,
//                               ),
//                             ),
//                             Row(
//                               children: [
//                                 MyImage(
//                                   imagePath: "coin.png",
//                                   height: Dimens.coinImgHeight,
//                                   width: Dimens.coinImgWidth,
//                                 ),
//                                 const SizedBox(
//                                   width: 5,
//                                 ),
//                                 MyText(
//                                   fontsizeWeb: 10,
//                                   color: white,
//                                   multilanguage: false,
//                                   text: transactionProvider
//                                           .transactionlist[index].coin
//                                           .toString() ??
//                                       "",
//                                   fontsizeNormal: 14,
//                                   fontweight: FontWeight.w600,
//                                 ),
//                                 const SizedBox(
//                                   width: 3,
//                                 ),
//                                 MyText(
//                                   fontsizeWeb: 10,
//                                   color: colorPrimary,
//                                   multilanguage: false,
//                                   text:
//                                       "-- ${formatDate(transactionProvider.transactionlist[index].createdAt.toString() ?? "")}",
//                                   fontsizeNormal: 12,
//                                   fontweight: FontWeight.w500,
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(
//                         width: 8,
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             );
//           } else {
//             return const NoData(title: 'nodata', subTitle: '');
//           }
//         }),
//         Obx(() {
//           if (transactionProvider.loadmore.value) {
//             return Container(
//               height: 50,
//               margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
//               child: Utils.pageLoader(),
//             );
//           } else {
//             return const SizedBox.shrink();
//           }
//         }),
//       ],
//     );
//   }

//   Widget webTransactionList() {
//     final HomeController transactionProvider = Get.find<HomeController>();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Obx(() {
//           if (transactionProvider.wallettransactionListModel.value.status ==
//                   200 &&
//               (transactionProvider.transactionlist.length ?? 0) > 0) {
//             return ResponsiveGridList(
//               minItemWidth: 500,
//               minItemsPerRow: 1,
//               maxItemsPerRow: 2,
//               horizontalGridSpacing: 10,
//               verticalGridSpacing: 10,
//               listViewBuilderOptions: ListViewBuilderOptions(
//                 scrollDirection: Axis.vertical,
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//               ),
//               children: List.generate(
//                 transactionProvider.transactionlist.length ?? 0,
//                 (index) {
//                   return Container(
//                     padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
//                     alignment: Alignment.center,
//                     height: Dimens.coinPacksContHeight,
//                     width: MediaQuery.of(context).size.width,
//                     decoration: BoxDecoration(
//                       color: darkappbgcolor,
//                       border: Border.all(
//                         width: 0.2,
//                         color: white,
//                       ),
//                       borderRadius: BorderRadius.circular(5),
//                     ),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Container(
//                                 alignment: Alignment.center,
//                                 height: 22,
//                                 padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
//                                 decoration: BoxDecoration(
//                                     color: colorPrimary,
//                                     borderRadius: BorderRadius.circular(5)),
//                                 child: MyText(
//                                   fontsizeWeb: 10,
//                                   color: black,
//                                   text: transactionProvider
//                                           .transactionlist[index].packageName
//                                           .toString() ??
//                                       "",
//                                   fontsizeNormal: 10,
//                                   fontweight: FontWeight.w600,
//                                 ),
//                               ),
//                               Row(
//                                 children: [
//                                   MyImage(
//                                     imagePath: "coin.png",
//                                     height: Dimens.coinImgHeight,
//                                     width: Dimens.coinImgWidth,
//                                   ),
//                                   const SizedBox(
//                                     width: 5,
//                                   ),
//                                   MyText(
//                                     fontsizeWeb: 10,
//                                     color: white,
//                                     multilanguage: false,
//                                     text: transactionProvider
//                                             .transactionlist[index].coin
//                                             .toString() ??
//                                         "",
//                                     fontsizeNormal: 14,
//                                     fontweight: FontWeight.w600,
//                                   ),
//                                   const SizedBox(
//                                     width: 3,
//                                   ),
//                                   MyText(
//                                     fontsizeWeb: 10,
//                                     color: colorPrimary,
//                                     multilanguage: false,
//                                     text:
//                                         "-- ${formatDate(transactionProvider.transactionlist[index].createdAt.toString() ?? "")}",
//                                     fontsizeNormal: 12,
//                                     fontweight: FontWeight.w500,
//                                   ),
//                                 ],
//                               )
//                             ],
//                           ),
//                         ),
//                         const SizedBox(
//                           width: 8,
//                         ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             );
//           } else {
//             return const NoData(title: 'nodata', subTitle: '');
//           }
//         }),
//         Obx(() {
//           if (transactionProvider.loadmore.value) {
//             return Container(
//               height: 50,
//               margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
//               child: Utils.pageLoader(),
//             );
//           } else {
//             return const SizedBox.shrink();
//           }
//         }),
//       ],
//     );
//   }

//   listShimmer() {
//     return SingleChildScrollView(
//       child: ListView.builder(
//         itemCount: 5,
//         shrinkWrap: true,
//         padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
//         itemBuilder: (BuildContext context, int index) {
//           return const Padding(
//             padding: EdgeInsets.all(8.0),
//             child: ShimmerWidget.roundcorner(
//               height: 90,
//               width: 400,
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
