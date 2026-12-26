import 'dart:io';
import 'package:double_back_to_close/double_back_to_close.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_upgrade_settings.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/utils.dart';
import 'package:fuodz/vendor/pages/profile/profile.page.dart';
import 'package:fuodz/vendor/pages/vendor/vendor_details.page.dart';
import 'package:fuodz/vendor/view_models/home.vm.dart';
import 'package:fuodz/widgets/base.page.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:stacked/stacked.dart';
import 'package:upgrader/upgrader.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

import 'order/orders.page.dart';

class VendorHomePage extends StatefulWidget {
  VendorHomePage({Key? key}) : super(key: key);

  @override
  _VendorHomePageState createState() => _VendorHomePageState();
}

class _VendorHomePageState extends State<VendorHomePage> {
  @override
  Widget build(BuildContext context) {
    return DoubleBack(
      message: "Press back again to close".tr(),
      child: ViewModelBuilder<HomeViewModel>.reactive(
        viewModelBuilder: () => HomeViewModel(context),
        onViewModelReady: (model) => model.initialise(),
        builder: (context, model, child) {
          return BasePage(
            body: UpgradeAlert(
              showIgnore: !AppUpgradeSettings.forceUpgrade(),
              shouldPopScope: () => !AppUpgradeSettings.forceUpgrade(),
              dialogStyle: Platform.isIOS
                  ? UpgradeDialogStyle.cupertino
                  : UpgradeDialogStyle.material, 
              child: PageView(
                controller: model.pageViewController,
                onPageChanged: model.onPageChanged,
                children: [
                  OrdersPage(),
                  //
                  Utils.vendorSectionPage(model.currentVendor),

                  VendorDetailsPage(),
                  VendorProfilePage(),
                ],
              ),
            ),
            bottomNavigationBar: VxBox( 
              child: SafeArea(
                child: GNav( 
                  gap: 8,
                  activeColor: Colors.white,
                  color: Colors.grey.shade600, 
                  iconSize: 24,
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  duration: Duration(seconds: 2),
                  curve: Curves.bounceInOut,
                  style: GnavStyle.oldSchool,
                  textSize: 14,
                  tabBorderRadius: 0,
                  tabs: [
                    GButton(
                      icon: Icons.inbox,
                      text: 'Orders'.tr(),
                      textColor: Colors.white,
                    ),
                    GButton(
                      icon: Utils.vendorIconIndicator(model.currentVendor),
                      text: Utils.vendorTypeIndicator(model.currentVendor).tr(),
                      textColor: Colors.white,
                    ),
                    GButton(
                      icon: Icons.cases,
                      text: 'Vendor'.tr(),
                      textColor: Colors.white,
                    ),
                    GButton(
                      icon: Icons.menu,
                      text: 'More'.tr(),
                      textColor: Colors.white,
                    ),
                  ],
                  selectedIndex: model.currentIndex,
                  
                  onTabChange: model.onTabChange,
                ),
              ),
            ).color(PaintColor.appBarColor).make(),
          );
        },
      ),
    );
  }
}
