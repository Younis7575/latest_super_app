import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fuodz/banking/views/screens/home/home_screen.dart'; 
import 'package:fuodz/banking/views/screens/transaction/transaction_screen.dart';
import 'package:fuodz/banking/views/screens/transfer/transfer_screen/transfer_screen.dart';
import 'package:get/get.dart'; 
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/my_color.dart';
import 'package:fuodz/banking/core/utils/my_images.dart';
import 'package:fuodz/banking/core/utils/my_strings.dart';
import 'package:fuodz/banking/core/utils/style.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';

class CustomBottomNav extends StatefulWidget {
  final int currentIndex;

  const CustomBottomNav({Key? key, required this.currentIndex})
      : super(key: key);

  @override
  State<CustomBottomNav> createState() => _CustomBottomNavState();
}

class _CustomBottomNavState extends State<CustomBottomNav> {
  var bottomNavIndex = 0;

  List<String> iconList = [
    MyImages.homeIcon,
    MyImages.transferIcon2,
    MyImages.transactionIcon, 
  ];
  final textList = [
    MyStrings.home,
    MyStrings.transfer,
    MyStrings.transaction,
    MyStrings.menu
  ];

  @override
  void initState() {
    bottomNavIndex = widget.currentIndex;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBottomNavigationBar.builder(
      height: 65,
      elevation: 10,
      itemCount: iconList.length,
      tabBuilder: (int index, bool isActive) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconList[index],
              height: 18,
              width: 18,
              color: isActive ? MyColor.primaryColor : MyColor.colorGrey,
            ),
            const SizedBox(height: Dimensions.space5),
            Text(textList[index].tr,
                style: interRegularExtraSmall.copyWith(
                    color: isActive ? MyColor.primaryColor : MyColor.colorGrey,
                    fontSize: Dimensions.fontSmall))
          ],
        );
      },
      backgroundColor: MyColor.colorWhite,
      gapLocation: GapLocation.none,
      leftCornerRadius: 0,
      rightCornerRadius: 0,
      onTap: (index) {
        _onTap(index);
      },
      activeIndex: bottomNavIndex,
    );
  }

  void _onTap(int index) {
    if (index == 0) {
      if (!(widget.currentIndex == 0)) {
        BankingHomeScreen();
      }
    } else if (index == 1) {
      if (!(widget.currentIndex == 1)) {
        TransferScreen();
      }
    } else if (index == 2) {
      if (!(widget.currentIndex == 2)) {
        TransactionScreen();
      }
    } 
    // else if (index == 3) {
    //   if (!(widget.currentIndex == 3)) {
    //     MenuScreen();
    //   }
    // }
  }
}
