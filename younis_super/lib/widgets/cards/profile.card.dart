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
import 'package:fuodz/client/views/pages/profile/gifpath.dart';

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
                    //icon: Icons.edit,
                    img: gifpath.edit,
                  ),
                  //change password
                  SizedBox(height: 20),
                  MenuItem(
                    title: "Change Password".tr(),
                    onPressed: model.openChangePassword,
                    //icon: Icons.password,
                    img: gifpath.pass,
                  ),
                  //referral
                  SizedBox(height: 20),
                  CustomVisibilty(
                    visible: AppStrings.enableReferSystem,
                    child: MenuItem(
                      title: "Refer & Earn".tr(),
                      onPressed: model.openRefer,
                      //icon: Icons.shape_line_rounded,
                      img: gifpath.earn,
                    ),
                  ),
                  //loyalty point

                  CustomVisibilty(
                    visible: AppFinanceSettings.enableLoyalty,
                    child: MenuItem(
                      title: "Loyalty Points".tr(),
                      onPressed: model.openLoyaltyPoint,
                     //icon: Icons.point_of_sale,
                    ),
                  ),
                  //Wallet
                  SizedBox(height: 20),
                  CustomVisibilty(
                    visible: AppUISettings.allowWallet,
                    child: MenuItem(
                      title: "Wallet".tr(),
                      onPressed: model.openWallet,
                     //icon: Icons.wallet,
                      img: gifpath.wallet,
                    ),
                  ),
                  //addresses
                  SizedBox(height: 20),
                  MenuItem(
                    title: "Delivery Addresses".tr(),
                    onPressed: model.openDeliveryAddresses,
                    //icon: Icons.location_city,
                    img: gifpath.route,
                  ),
                  //favourites
                  SizedBox(height: 20),
                  MenuItem(
                    title: "Favourites".tr(),
                    onPressed: model.openFavourites,
                    //icon: Icons.favorite,
                    img: gifpath.fav,
                  ),
                  //
                  SizedBox(height: 20),
                  MenuItem(
                    //icon: Icons.logout_sharp,
                    child: "Logout".tr().text.red500.make(),
                    onPressed: model.logoutPressed,
                    suffix: Icon(
                      Icons.logout,
                      size: 16,
                    ),
                  ),
                  SizedBox(height: 20),
                  MenuItem(
                   // icon: Icons.delete_forever_outlined,
                    child: "Delete Account".tr().text.red500.make(),
                    onPressed: model.deleteAccount,
                    suffix: Icon(
                      Icons.delete,
                      size: 16,
                      color: Vx.red400,
                    ),
                  ),
                  //
                  UiSpacer.vSpace(15),
                ],
              ).p12(),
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
