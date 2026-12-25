// import 'package:flutter/material.dart';
// import 'package:fuodz/constants/app_images.dart';
// import 'package:fuodz/vendor/view_models/splash.vm.dart';
// import 'package:fuodz/vendor/widgets/base.page.dart';
// import 'package:stacked/stacked.dart';
// import 'package:velocity_x/velocity_x.dart';
// import 'package:localize_and_translate/localize_and_translate.dart';

// class SplashPage extends StatelessWidget {
//   const SplashPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BasePage(
//       body: ViewModelBuilder<SplashViewModel>.reactive(
//         viewModelBuilder: () => SplashViewModel(context),
//         onViewModelReady: (vm) => vm.initialise(),
//         builder: (context, model, child) {
//           return VStack(
//             [
//               //
//               Column(
//                 children: [
//                   Image.asset(AppImages.appLogo)
//                       .wh(context.percentWidth * 45, context.percentWidth * 45)
//                       .box
//                       .clip(Clip.antiAlias)
//                       .roundedSM
//                       .makeCentered()
//                       .py12(),
//                   Text("POWERED BY KONNECT CITY")
//                 ],
//               ),
              
//               "Loading Please wait...".tr().text.makeCentered(),
              

           
//             ],
//           ).centered();
//         },
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_images.dart';
import 'package:fuodz/vendor/view_models/splash.vm.dart';
import 'package:fuodz/vendor/widgets/base.page.dart';
import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BasePage(
      body: ViewModelBuilder<SplashViewModel>.reactive(
        viewModelBuilder: () => SplashViewModel(context),
        onViewModelReady: (vm) => vm.initialise(),
        builder: (context, model, child) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Image
              Image.asset(AppImages.appLogo)
                  .wh(context.percentWidth * 45, context.percentWidth * 45)
                  .box
                  .clip(Clip.antiAlias)
                  .roundedSM
                  .make(),

              // Loading Text below the image
              SizedBox(height: 20), // Adding some space between image and text
              Text(
                "POWERED BY KONNECT CITY".tr(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ).centered();
        },
      ),
    );
  }
}
