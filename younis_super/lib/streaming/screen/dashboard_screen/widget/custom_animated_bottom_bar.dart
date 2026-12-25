import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';


class CustomAnimatedBottomBar extends StatelessWidget {
  const CustomAnimatedBottomBar({
    Key? key,
    this.selectedIndex = 0,
    this.showElevation = true,
    this.mainAxisAlignment = MainAxisAlignment.spaceBetween,
    required this.containerHeight,
    required this.items,
    required this.onItemSelected,
  }) : super(key: key);

  final int selectedIndex;
  final bool showElevation;
  final List<BottomNavyBarItem> items;
  final ValueChanged<int> onItemSelected;
  final MainAxisAlignment mainAxisAlignment;
  final double containerHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      // color: Theme.of(context).cardColor,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: PaintColor.appBarColor,
           
          ),

          width: MediaQuery.of(context).size.width,
          height: containerHeight,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),

          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: items.map((item) {
              var index = items.indexOf(item);
              return GestureDetector(
                onTap: () => onItemSelected(index),
                child: _ItemWidget(
                  item: item,
                  isSelected: index == selectedIndex,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _ItemWidget extends StatelessWidget {
  final bool isSelected;
  final BottomNavyBarItem item;

  const _ItemWidget({
    Key? key,
    required this.isSelected,
    required this.item,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      selected: isSelected,
      child: AnimatedContainer(
        height: double.maxFinite,
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        curve: Curves.linear,
        constraints: const BoxConstraints(minWidth: 40),
        child: Row(
          children: <Widget>[
            item.image,
            if (isSelected)
              Text(
                '  ${item.title}',
                style: TextStyle(color:AppColor.primaryColor,),
              ),
          ],
        ),
      ),
    );
  }
}

class BottomNavyBarItem {
  BottomNavyBarItem({
    required this.image,
    required this.title,
    this.textAlign,
  });

  final Widget image;
  final String title;
  final TextAlign? textAlign;
}
