import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/style.dart';

class TransferCard extends StatelessWidget {
  const TransferCard({
    Key? key,
    required this.icon,
    required this.title,
    required this.press,
    this.isSelected = false,
  }) : super(key: key);

  final IconData icon; // Changed from String to IconData
  final String title;
  final VoidCallback press;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: press,
      child: CustomOutline(
            // size: const Size(150, 150),
            // painter: PaintBox(context),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.space15, vertical: Dimensions.space25),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            
            color: isSelected
                ? AppColor.primaryColor
                : Colors.transparent,
            borderRadius: BorderRadius.zero,
            // border: Border.all(
            //     color: isSelected ? MyColor.primaryColor : MyColor.colorWhite),
            // boxShadow: [
            //   BoxShadow(
            //     color: Colors.grey,
            //     spreadRadius: 2,
            //     blurRadius: 2,
            //     offset: const Offset(0, 3),
            //   ),
            // ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 35,
                width: 35,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(Dimensions.space10 / 5),
                decoration: BoxDecoration(
                  color: isSelected ? AppColor.shimmerBaseColor : AppColor.shimmerBaseColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  // Replaced SvgPicture.asset with Icon widget
                  icon,
                  color: isSelected ? AppColor.primaryColor : Colors.grey,
                  size: 17.5, // You can adjust the size as needed
                ),
              ),
              const SizedBox(height: Dimensions.space15),
              Text(
                title.tr,
                textAlign: TextAlign.center,
                style: interRegularSmall.copyWith(
                  color: isSelected ? AppColor.shimmerBaseColor : Colors.grey,
                  fontSize: Dimensions.fontDefault,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
