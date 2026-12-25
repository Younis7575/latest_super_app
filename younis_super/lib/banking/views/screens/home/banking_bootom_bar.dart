import 'package:flutter/material.dart'; 
import 'package:fuodz/banking/views/screens/deposits/bank_deposit_view.dart';
import 'package:fuodz/banking/views/screens/home/new_latest_transaction_view.dart'; 
import 'package:fuodz/banking/views/screens/withdraw/bank_withdraw_view.dart';
import 'package:fuodz/client/views/pages/wallet/wallet.page.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';

class BankingBottomNavBar extends StatefulWidget {
  const BankingBottomNavBar({Key? key}) : super(key: key);

  @override
  State<BankingBottomNavBar> createState() => _BankingBottomNavBarState();
}

class _BankingBottomNavBarState extends State<BankingBottomNavBar> {
  int index = 0;
  final screens = [
    LatestNewTransactionView(),
    BankWithdrawView(),
    BankDepositeView(),
    WalletPage(), 
  ];

  final ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold( 
      backgroundColor: PaintColor.appBarColor,
      body: screens[index],
      bottomNavigationBar: BottomNavigationBar(
       backgroundColor: PaintColor.appBarColor,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(gifpath.home1, height: 30, width: 25, color: Colors.white70),
            activeIcon: Image.asset(gifpath.home1, height: 30, width: 25, color: AppColor.primaryColor),
            label:  "Home",
          ),
          BottomNavigationBarItem(
            icon: Image.asset(gifpath.withdraw, height: 30, width: 25, color: Colors.white70),
            activeIcon: Image.asset(gifpath.withdraw, height: 30, width: 25, color: AppColor.primaryColor),
            label:  "Withdraw",
          ),
          BottomNavigationBarItem(
            icon: Image.asset(gifpath.deposit1, height: 30, width: 25, color: Colors.white70),
            activeIcon: Image.asset(gifpath.deposit1, height: 30, width: 25, color: AppColor.primaryColor),
            label: "Deposit",
          ),
          BottomNavigationBarItem(
            icon: Image.asset(gifpath.wallet, height: 30, width: 25, color: Colors.white70),
            activeIcon: Image.asset(gifpath.wallet, height: 30, width: 25, color: AppColor.primaryColor),
            label: "Wallet",
          ),
        ],
        selectedLabelStyle: TextStyle(
          color: Theme.of(context).textTheme.bodyMedium!.color,
          fontSize: 8,
        ),
        type: BottomNavigationBarType.fixed,
        unselectedLabelStyle:TextStyle(
          color: AppColor.shimmerBaseColor,
          fontSize: 8,
        ),
        unselectedItemColor: Colors.white70,
        selectedItemColor:AppColor.primaryColor,
        onTap: (i) {
          setState(() {
            index = i;
          });
        },
        currentIndex: index,
      ),
    );
  }
}
