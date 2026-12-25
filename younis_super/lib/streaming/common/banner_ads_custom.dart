// import 'package:flutter/material.dart';
// import 'package:fuodz/streaming/services/ads_service.dart';
// import 'package:fuodz/streaming/services/subscription_config.dart';

// class BannerAdsCustom extends StatefulWidget {
//   const BannerAdsCustom({super.key});

//   @override
//   State<BannerAdsCustom> createState() => _BannerAdsCustomState();
// }

// class _BannerAdsCustomState extends State<BannerAdsCustom> {
//    @override
//   void initState() {
     
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: bannerAd != null && !isSubscribe
//           ? SafeArea(
//               top: false,
//               child: SizedBox(
//                 width: bannerAd?.size.width.toDouble(),
//                 height: bannerAd?.size.height.toDouble(),
//                 child: AdWidget(ad: bannerAd!),
//               ),
//             )
//           : const SizedBox(),
//     );
//   }

//   void getBannerAds() {
//     AdsService.loadBannerAd(
//       onAdLoaded: (p0) {
//         bannerAd = p0 as BannerAd;
//         setState(() {});
//       },
//     );
//   }
// }
