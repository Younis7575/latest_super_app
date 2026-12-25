
import 'package:flutter/material.dart';
import 'package:fuodz/client/views/pages/wallet/wallet.page.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:get/get.dart';
import 'package:fuodz/fundraising/views/screens/navabrbundung/funding_bottombar_controller.dart';
import 'package:fuodz/fundraising/views/screens/dashboard/dashboard_screen.dart';
import 'package:fuodz/fundraising/views/screens/drawer/donate_history/donate_history_screen.dart';
import 'package:fuodz/fundraising/views/screens/drawer/events/events_screen.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';

class FundingBottomBarScreen extends StatefulWidget {
  
  @override
  State<FundingBottomBarScreen> createState() => _FundingBottomBarScreenState();
}

class _FundingBottomBarScreenState extends State<FundingBottomBarScreen> {
  final FundingBottomBarController controller = Get.put(FundingBottomBarController());

  int index = 0;

  final List<Widget> screens = [
    FundraisingDashboardScreen(),
    EventsScreen(),
    DonateHistoryScreen(),
    WalletPage()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[index],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: PaintColor.appBarColor,
        elevation: 10,
        items: [
          BottomNavigationBarItem(
            backgroundColor:  PaintColor.appBarColor,
            icon: Image.asset(gifpath.home2,
                height: 30,width: 25,
                color: index == 0 ? AppColor.primaryColor : AppColor.shimmerBaseColor),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            backgroundColor: PaintColor.appBarColor,
            icon: Image.asset(gifpath.calendar,
                height: 30,width: 25,
                color: index == 1 ? AppColor.primaryColor : AppColor.shimmerBaseColor),
            label: 'Events',
          ),
          BottomNavigationBarItem(
            backgroundColor: PaintColor.appBarColor,
            icon: Image.asset(gifpath.history,
                height: 30,width: 25,
                color: index == 2 ? AppColor.primaryColor : AppColor.shimmerBaseColor),
            label: 'History',
          ),
          BottomNavigationBarItem(
            backgroundColor: PaintColor.appBarColor,
            icon: Image.asset(gifpath.wallet,
                height: 30,width: 25,
                color: index == 3 ? AppColor.primaryColor : AppColor.shimmerBaseColor),
            label: 'Wallet',
          ),
        ],
        currentIndex: index,
        selectedItemColor: AppColor.primaryColor,
        unselectedItemColor: Theme.of(context).textTheme.bodyMedium!.color,
        onTap: (i) {
          setState(() {
            index = i;
          });
        },
      ),
    );
  }
}
