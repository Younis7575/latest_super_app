import 'dart:io';

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:double_back_to_close/double_back_to_close.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_ui_settings.dart';
import 'package:fuodz/constants/app_upgrade_settings.dart';
import 'package:fuodz/services/location.service.dart';
import 'package:fuodz/client/views/pages/profile/profile.page.dart';
import 'package:fuodz/client/view_models/home.vm.dart';
import 'package:fuodz/widgets/base.page.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:stacked/stacked.dart';
import 'package:upgrader/upgrader.dart';
import 'package:velocity_x/velocity_x.dart';

import 'order/orders.page.dart';
import 'search/main_search.page.dart';
import 'welcome/widgets/cart.fab.dart';

class HomePage extends StatefulWidget {
  HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late HomeViewModel vm;
  @override
  void initState() {
    super.initState();
    vm = HomeViewModel(context);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) {
        LocationService.prepareLocationListener();
        vm.initialise();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DoubleBack(
      message: "Press back again to close".tr(),
      child: ViewModelBuilder<HomeViewModel>.reactive(
        viewModelBuilder: () => vm,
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
                  model.homeView,
                  OrdersPage(),
                  MainSearchPage(),
                  ProfilePage(
                    viewContext: context,
                  ),
                ],
              ),
            ),
            fab: AppUISettings.showCart ? CartHomeFab(model) : null,
            fabLocation: AppUISettings.showCart
                ? FloatingActionButtonLocation.centerDocked
                : null,
            bottomNavigationBar: AnimatedBottomNavigationBar.builder(
              itemCount: 4,
              backgroundColor:PaintColor.appBarColor,
            
              blurEffect: true,
              shadow: BoxShadow(),
              activeIndex: model.currentIndex,
              onTap: model.onTabChange,
              gapLocation: GapLocation.center,
              notchSmoothness: NotchSmoothness.softEdge,
              leftCornerRadius: 0,
              rightCornerRadius: 0,
              tabBuilder: (int index, bool isActive) {
                final color = isActive
                    ? PaintColor.selectedAppbarTextColor
                    : PaintColor.unselectedAppbarTextColor;

                List<String> titles = [
                  "Home".tr(),
                  "Orders".tr(),
                  "Search".tr(),
                  "More".tr(),
                ];

                List<String> icons = [
                  gifpath.home1,
                  gifpath.order,
                  gifpath.search1,
                  gifpath.more,
                ];

                Widget tab = Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      icons[index],
                      width: 20,
                      height: 20,
                      color: color,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(3),
                      child: titles[index]
                          .text
                          .fontWeight(
                            isActive ? FontWeight.bold : FontWeight.normal,
                          )
                          .color(color)
                          .make(),
                    ),
                  ],
                );

                return tab;
              },
            ),
          );
        },
      ),
    );
  }
}
