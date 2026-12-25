// ignore_for_file: must_be_immutable

import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart'; 
import '../../utils/dimensions.dart';


class SelectAmountButtonWidget extends StatelessWidget {
  SelectAmountButtonWidget(
      {Key? key,
      required this.value,
      required this.groupValue,
      required this.title,
      required this.onChanged})
      : super(key: key);
  final int value;
  final int groupValue;
  final String title;

  void Function(int?)? onChanged;

  @override
  Widget build(BuildContext context) { 
    return InkWell(
        onTap: () {
          bool selected = value != groupValue;
          if (selected) {
            onChanged!(value);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CutCard(
            painter: RectangleCard(),
            child: Container(
              alignment: Alignment.center,
              height: Dimensions.buttonHeight,
              padding:
                  EdgeInsets.symmetric(horizontal: Dimensions.marginSize * 0.5),
              width: 170,
              decoration: BoxDecoration(
                  // border: Border.all(
                  //     width: 1,
                  //     color: CustomColor.primaryColor, ),
                  // borderRadius: BorderRadius.zero,
                  // color:AppColor.primaryColor,
                      ),
              child: Text(
                title,
                style: TextStyle(color: AppColor.shimmerBaseColor),
              ),
            ),
          ),
        ));
  }
}
