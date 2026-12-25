// import 'package:fuodz/E-School/Controller/appLocalizationCubit.dart';
// import 'package:fuodz/E-School/data/models/appLanguage.dart';
// import 'package:fuodz/E-School/utils/appLanguages.dart';
// import 'package:fuodz/E-School/utils/labelKeys.dart';
// import 'package:fuodz/E-School/utils/uiUtils.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// class ChangeLanguageBottomsheetContainer extends StatelessWidget {
//   const ChangeLanguageBottomsheetContainer({Key? key}) : super(key: key);

//   Widget _buildAppLanguageTile({
//     required AppLanguage appLanguage,
//     required BuildContext context,
//     required String currentSelectedLanguageCode,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10.0),
//       child: GestureDetector(
//         onTap: () {
//           context
//               .read<AppLocalizationCubit>()
//               .changeLanguage(appLanguage.languageCode);
//         },
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(2),
//               width: 20,
//               height: 20,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 border: Border.all(
//                   color: Theme.of(context).colorScheme.primary,
//                   width: 1.75,
//                 ),
//               ),
//               child: Container(
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: appLanguage.languageCode == currentSelectedLanguageCode
//                       ? Theme.of(context).colorScheme.primary
//                       : Theme.of(context).scaffoldBackgroundColor,
//                 ),
//               ),
//             ),
//             const SizedBox(
//               width: 15,
//             ),
//             Text(
//               appLanguage.languageName,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Theme.of(context).colorScheme.secondary,
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.symmetric(
//         horizontal: MediaQuery.of(context).size.width * (0.075),
//         vertical: MediaQuery.of(context).size.height * (0.05),
//       ),
//       width: MediaQuery.of(context).size.width,
//       decoration: BoxDecoration(
//         color: Theme.of(context).scaffoldBackgroundColor,
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(UiUtils.bottomSheetTopRadius),
//           topRight: Radius.circular(UiUtils.bottomSheetTopRadius),
//         ),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             UiUtils.getTranslatedLabel(context, appLanguageKey),
//             style: TextStyle(
//               fontSize: 16.0,
//               color: Theme.of(context).colorScheme.secondary,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: 10.0),
//             child: Divider(
//               color: Theme.of(context).colorScheme.onBackground,
//             ),
//           ),
//           BlocBuilder<AppLocalizationCubit, AppLocalizationState>(
//             builder: (context, state) {
//               return Column(
//                 children: appLanguages
//                     .map(
//                       (appLanguage) => _buildAppLanguageTile(
//                         appLanguage: appLanguage,
//                         context: context,
//                         currentSelectedLanguageCode:
//                             state.language.languageCode,
//                       ),
//                     )
//                     .toList(),
//               );
//             },
//           )
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:fuodz/E-School/Controller/appLocalizationCubit.dart';
import 'package:fuodz/E-School/data/models/appLanguage.dart';
import 'package:fuodz/E-School/utils/appLanguages.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:fuodz/social/components/giphy/src/l10n/lang/lt.dart';
import 'package:get/get.dart';

class ChangeLanguageBottomsheetContainer extends StatelessWidget {
  const ChangeLanguageBottomsheetContainer({Key? key}) : super(key: key);

  Widget _buildAppLanguageTile({
    required AppLanguage appLanguage,
    required BuildContext context,
    required String currentSelectedLanguageCode,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: GestureDetector(
        onTap: () {
          // Change language using GetX
          Get.find<AppLocalizationController>()
              .changeLanguage(appLanguage.languageCode);
        },
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1.75,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: appLanguage.languageCode == currentSelectedLanguageCode
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).scaffoldBackgroundColor,
                ),
              ),
            ),
            const SizedBox(
              width: 15,
            ),
            Text(
              appLanguage.languageName,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.secondary,
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Use GetX to handle language selection
    final localizationController = Get.find<AppLocalizationController>();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(context).size.width * (0.075),
        vertical: MediaQuery.of(context).size.height * (0.05),
      ),
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(UiUtils.bottomSheetTopRadius),
          topRight: Radius.circular(UiUtils.bottomSheetTopRadius),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            UiUtils.getTranslatedLabel(context, appLanguageKey),
            style: TextStyle(
              fontSize: 16.0,
              color: Theme.of(context).colorScheme.secondary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: Divider(
              color: Theme.of(context).colorScheme.onBackground,
            ),
          ),
          // Use Obx for reactive language changes
          Obx(() {
            return Column(
              children: appLanguages
                  .map(
                    (appLanguage) => _buildAppLanguageTile(
                      appLanguage: appLanguage,
                      context: context,
                      currentSelectedLanguageCode:
                          localizationController.currentLanguageCode.value,
                    ),
                  )
                  .toList(),
            );
          }),
        ],
      ),
    );
  }
}
