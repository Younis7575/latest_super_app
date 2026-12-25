import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_images.dart';
import 'package:fuodz/vendor/view_models/profile.vm.dart';
import 'package:fuodz/vendor/pages/profile/paymet_accounts.page.dart';
import 'package:fuodz/widgets/busy_indicator.dart';
import 'package:fuodz/vendor/widgets/menu_item.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

class ProfileCard extends StatelessWidget {
  const ProfileCard(this.model, {Key? key}) : super(key: key);

  final ProfileViewModel model;
  @override
  Widget build(BuildContext context) {
    return VStack(
      [
        //profile card
        (model.isBusy || model.currentUser == null)
            ? BusyIndicator().centered().p20()
            : HStack(
                [
                  //
                  CachedNetworkImage(
                    imageUrl: model.currentUser!.photo,
                    progressIndicatorBuilder: (context, imageUrl, progress) {
                      return BusyIndicator();
                    },
                    errorWidget: (context, imageUrl, progress) {
                      return Image.asset(
                        AppImages.user,
                      );
                    },
                  )
                      .wh(Vx.dp64, Vx.dp64)
                      .box
                      .roundedFull
                      .clip(Clip.antiAlias)
                      .make(),

                  //
                  VStack(
                    [
                      //name
                      model.currentUser!.name.text.xl.semiBold.make(),
                      //email
                      model.currentUser!.email.text.light.make(),
                    ],
                  ).px20().expand(),

                  //
                ],
              ).p12(), 
        MenuItem(
          title: "Payment Accounts".tr(),
          onPressed: () {
            context.push((ctx) => PaymentAccountsPage());
          },
          topDivider: true,
        ),
        //
        MenuItem(
          title: "Edit Profile".tr(),
          onPressed: model.openEditProfile,
          topDivider: true,
        ),
        //change password
        MenuItem(
          title: "Change Password".tr(),
          onPressed: model.openChangePassword,
          topDivider: true,
        ),
        //
        MenuItem(
          child: "Logout".tr().text.bold.lg.make(),
          onPressed: model.logoutPressed,
          suffix: Icon(
            Icons.logout,
            size: 16,
          ),
        ),
        MenuItem(
          child: "Delete Account".tr().text.red500.lg.make(),
          onPressed: model.deleteAccount,
          divider: false,
          suffix: Icon(
            Icons.delete,
            size: 16,
            color: Vx.red500,
          ),
        ),
      ],
    )
        .wFull(context)
        .box 
        .color(Colors.transparent) 
        .make();
  }
}
