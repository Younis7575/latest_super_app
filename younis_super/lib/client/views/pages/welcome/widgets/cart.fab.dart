import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/utils.dart';
import 'package:fuodz/client/view_models/home.vm.dart';
import 'package:velocity_x/velocity_x.dart';

class CartHomeFab extends StatelessWidget {
  const CartHomeFab(this.model, {Key? key}) : super(key: key);

  final HomeViewModel model;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: PaintColor.PaintNeon,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      onPressed: model.openCart,
      child: Icon(
        Icons.shopping_cart,
        color: Colors.white,
      ).badge(
        position:
            Utils.isArabic ? VxBadgePosition.leftTop : VxBadgePosition.rightTop,
        count: model.totalCartItems,
        color: Colors.white,
        textStyle: context.textTheme.bodyLarge?.copyWith(
          color: PaintColor.PaintNeon,
          fontSize: 10,
        ),
      ),
    );
    // : SizedBox(
    //     height: 40,
    //     child: FloatingActionButton.extended(
    //       backgroundColor: AppColor.primaryColorDark,
    //       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    //       onPressed: model.openCart,
    //       icon: Icon(
    //         Icons.shopping_cart_faw,
    //         color: Colors.white,
    //       ).badge(
    //         position: Utils.isArabic
    //             ? VxBadgePosition.leftTop
    //             : VxBadgePosition.rightTop,
    //         count: model.totalCartItems,
    //         color: Colors.white,
    //         textStyle: context.textTheme.bodyLarge?.copyWith(
    //           color: AppColor.primaryColor,
    //           fontSize: 10,
    //         ),
    //       ),
    //       label: "Cart".tr().text.white.make(),
    //     ),
    //   );
  }
}
