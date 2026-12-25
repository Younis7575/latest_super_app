// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:fuodz/streaming/common/common_fun.dart';
// // import 'package:fuodz/streaming/utils/color_res.dart';
// import 'package:fuodz/streaming/utils/font_res.dart';
// import 'package:fuodz/streaming/utils/url_res.dart';

// class PolicyText extends StatelessWidget {
//   const PolicyText({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: RichText(
//         text: TextSpan(
//           text: 'By proceeding forward, You agree to the\n',
//           style: const TextStyle(
//               fontFamily: FontRes.medium,
//               fontSize: 12,
//               color: ColorRes.mountainMist),
//           children: [
//             TextSpan(
//                 text: S.of(context).privacyPolicy,
//                 style: Theme.of(context)
//                     .textTheme
//                     .titleLarge
//                     ?.copyWith(fontFamily: FontRes.semiBold, fontSize: 12),
//                 recognizer: TapGestureRecognizer()
//                   ..onTap = () {
//                     CommonFun.loadUrl(UrlRes.privacyPolicy);
//                   }),
//             TextSpan(
//               text: ' ${S.of(context).and} ',
//               style: const TextStyle(
//                   fontFamily: FontRes.medium,
//                   fontSize: 12,
//                   color: ColorRes.mountainMist),
//             ),
//             TextSpan(
//               text: S.of(context).termsConditions,
//               style: Theme.of(context)
//                   .textTheme
//                   .titleLarge
//                   ?.copyWith(fontFamily: FontRes.semiBold, fontSize: 12),
//               recognizer: TapGestureRecognizer()
//                 ..onTap = () {
//                   CommonFun.loadUrl(UrlRes.termsOfUse);
//                 },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
