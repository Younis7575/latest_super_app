// // import 'package:flutter/material.dart';
// import 'package:purchases_flutter/purchases_flutter.dart';
// import 'package:fuodz/streaming/utils/color_res.dart';
// import 'package:fuodz/streaming/utils/font_res.dart';
// import 'package:fuodz/streaming/utils/theme.dart';

// class ProCard extends StatelessWidget {
//   final int index;
//   final int currentIndex;
//   final Package? package;

//   const ProCard({
//     super.key,
//     required this.index,
//     required this.currentIndex,
//     this.package,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
//       padding: const EdgeInsets.all(2),
//       decoration: BoxDecoration(
//         color: currentIndex == index
//             ? null
//             : (!isLightMode ? ColorRes.darkJungleGreen : ColorRes.mercury),
//         gradient: currentIndex == index
//             ? const LinearGradient(
//                 colors: [ColorRes.bamboo, ColorRes.pastelOrange],
//                 begin: Alignment.centerLeft,
//                 end: Alignment.centerRight)
//             : null,
//         shape: SmoothRectangleBorder(
//           borderRadius: SmoothBorderRadius(
//             cornerRadius: 18,
//             cornerSmoothing: 1,
//           ),
//         ),
//       ),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
//         decoration: BoxDecoration(
//           shape: SmoothRectangleBorder(
//             borderRadius:
//                 SmoothBorderRadius(cornerRadius: 16, cornerSmoothing: 1),
//           ),
//           color: !isLightMode ? ColorRes.darkJungleGreen2 : ColorRes.whiteSmoke,
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     package?.storeProduct.title ?? '',
//                     style: Theme.of(context)
//                         .textTheme
//                         .titleLarge
//                         ?.copyWith(fontFamily: FontRes.semiBold, fontSize: 18),
//                   ),
//                   const SizedBox(
//                     height: 3,
//                   ),
//                   Text(
//                     package?.storeProduct.description ?? '',
//                     style: const TextStyle(
//                       color: ColorRes.mountainMist,
//                       fontSize: 13,
//                       fontFamily: FontRes.regular,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 50),
//             Text(
//               package?.storeProduct.priceString ?? '',
//               style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                     fontFamily: FontRes.bold,
//                     fontSize: 23,
//                   ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
