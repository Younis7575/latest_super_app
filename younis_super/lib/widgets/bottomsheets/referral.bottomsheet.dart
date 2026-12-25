import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_images.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/extensions/dynamic.dart';
import 'package:fuodz/client/extensions/string.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/utils/utils.dart';
import 'package:fuodz/client/view_models/profile.vm.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class ReferralBottomsheet extends StatelessWidget {
  const ReferralBottomsheet(
    this.profileViewModel, {
    Key? key,
  }) : super(key: key);

  //
  final ProfileViewModel profileViewModel;

  //
  @override
  Widget build(BuildContext context) {
    return  
        VStack(
          [
            //image
            Image.asset(
              AppImages.refer,
              width: context.percentWidth * 60,
              height: context.percentWidth * 60,
            ).centered(),
            //title
            "Refer & Earn".tr().text.semiBold.xl.makeCentered().py4(),
            "Share this code with your family and friends and you could earn %s when they completed their first order"
                .tr()
                .fill([
                  "${AppStrings.currencySymbol} ${AppStrings.referAmount}"
                      .currencyFormat(),
                ])
                .text
                .center
                .makeCentered(),
            UiSpacer.verticalSpace(),
            UiSpacer.verticalSpace(),
            //referral code
            HStack(
              [
                //code
                "${profileViewModel.currentUser?.code}"
                    .text
                    .semiBold
                    .make()
                    .px32()
                    .py12()
                    .box
                    .color(PaintColor.PaintNeon)
                    .make(),
                //share button
                "Share"
                    .tr()
                    .text
                    .color(Utils.isDark(AppColor.primaryColor)
                        ? PaintColor.PaintNeon
                        : PaintColor.PaintNeon)
                    .make()
                    .box
                    .p12
                    .color(Colors.transparent)
                    .make()
                    .material()
                    .onInkTap(profileViewModel.shareReferralCode),
              ],
            )
                .box
                // .// roundedSM
                .clip(Clip.antiAlias)
                .make()
                .centered(),
          ],
        )
            .p20()
            .scrollVertical()
            .hThreeForth(context)
            .box
            .color(Colors.transparent)
            .topRounded()
            .make();
      
  }
}
