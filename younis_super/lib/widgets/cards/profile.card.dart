import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_finance_settings.dart';
import 'package:fuodz/constants/app_images.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/constants/app_ui_settings.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/client/view_models/profile.vm.dart';
import 'package:fuodz/widgets/busy_indicator.dart';
import 'package:fuodz/widgets/cards/custom.visibility.dart';
import 'package:fuodz/widgets/menu_item.dart';
import 'package:fuodz/widgets/states/empty.state.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class ProfileCard extends StatelessWidget {
  const ProfileCard(this.model, {Key? key}) : super(key: key);

  final ProfileViewModel model;
  @override
  Widget build(BuildContext context) {
    return model.authenticated
        ? VStack(
            [
              //profile card
              HStack(
                [
                  //
                  CachedNetworkImage(
                    imageUrl: model.currentUser?.photo ?? "",
                    progressIndicatorBuilder: (context, imageUrl, progress) {
                      return BusyIndicator();
                    },
                    errorWidget: (context, imageUrl, progress) {
                      return Image.asset(
                        AppImages.user,
                      );
                    },
                  ).wh(Vx.dp64, Vx.dp64).box.clip(Clip.antiAlias).make(),

                  //
                  VStack(
                    [
                      //name
                      model.currentUser!.name.text.xl.semiBold.make(),
                      //email
                      model.currentUser!.email.text.light.make(),
                      //share invation code
                      AppStrings.enableReferSystem
                          ? "Share referral code"
                              .tr()
                              .text
                              .sm
                              .color(context.textTheme.bodyLarge!.color)
                              .make()
                              .box
                              .px4
                              // .// roundedSM
                              .border(color: Colors.grey)
                              .make()
                              .onInkTap(model.shareReferralCode)
                              .py4()
                          : UiSpacer.emptySpace(),
                    ],
                  ).px20().expand(),

                  //
                ],
              ).p12(),

              //
              VStack(
                [
                  MenuItem(
                    title: "Edit Profile".tr(),
                    onPressed: model.openEditProfile,
                    icon: Icons.edit_outlined,
                  ),
                  //change password
                  SizedBox(height: 16),
                  MenuItem(
                    title: "Change Password".tr(),
                    onPressed: model.openChangePassword,
                    icon: Icons.lock_outline,
                  ),
                  //referral
                  if (AppStrings.enableReferSystem) SizedBox(height: 16),
                  CustomVisibilty(
                    visible: AppStrings.enableReferSystem,
                    child: MenuItem(
                      title: "Refer & Earn".tr(),
                      onPressed: model.openRefer,
                      icon: Icons.card_giftcard,
                    ),
                  ),
                  //loyalty point
                  if (AppFinanceSettings.enableLoyalty) SizedBox(height: 16),
                  CustomVisibilty(
                    visible: AppFinanceSettings.enableLoyalty,
                    child: MenuItem(
                      title: "Loyalty Points".tr(),
                      onPressed: model.openLoyaltyPoint,
                      icon: Icons.stars_outlined,
                    ),
                  ),
                  //Wallet
                  if (AppUISettings.allowWallet) SizedBox(height: 16),
                  CustomVisibilty(
                    visible: AppUISettings.allowWallet,
                    child: MenuItem(
                      title: "Wallet".tr(),
                      onPressed: model.openWallet,
                      icon: Icons.account_balance_wallet_outlined,
                    ),
                  ),
                  //addresses
                  SizedBox(height: 16),
                  MenuItem(
                    title: "Delivery Addresses".tr(),
                    onPressed: model.openDeliveryAddresses,
                    icon: Icons.location_on_outlined,
                  ),
                  //favourites
                  SizedBox(height: 16),
                  MenuItem(
                    title: "Favourites".tr(),
                    onPressed: model.openFavourites,
                    icon: Icons.favorite_border,
                  ),
                  //
                  SizedBox(height: 16),
                  MenuItem(
                    icon: Icons.logout,
                    child: "Logout".tr().text.red500.make(),
                    onPressed: model.logoutPressed,
                  ),
                  SizedBox(height: 16),
                  MenuItem(
                    icon: Icons.delete_outline,
                    child: "Delete Account".tr().text.red500.make(),
                    onPressed: model.deleteAccount,
                  ),
                ],
              ).py12(),
            ],
          )
            .wFull(context)
            .box 
            // .shadow
            // .color(Colors.transparent)
            .make()
        : EmptyState(
            auth: true,
            showAction: true,
            actionPressed: model.openLogin,
          ).py12();
  }
}
