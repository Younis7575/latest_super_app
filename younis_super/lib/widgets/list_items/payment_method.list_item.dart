import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/client/models/payment_method.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart'; 
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/widgets/custom_image.view.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../constants/ui_data/ui_color.dart';

class PaymentOptionListItem extends StatelessWidget {
  const PaymentOptionListItem(
    this.paymentMethod, {
    this.selected = false,
    Key? key,
    required this.onSelected,
  }) : super(key: key);

  final bool selected;
  final PaymentMethod paymentMethod;
  final Function(PaymentMethod) onSelected;

  @override
  Widget build(BuildContext context) {
    return CustomOutline( 
      child: HStack(
        [
          //
          CustomImage(
            imageUrl: paymentMethod.photo,
            width: Vx.dp48,
            height: Vx.dp48,
            boxFit: BoxFit.contain,
          ).px4().py8(),
          //
          paymentMethod.name.text.medium.make().expand(),
          UiSpacer.horizontalSpace(),
        ],
      )
          .box 
          .border(
            color: selected
                ? PaintColor.appBarColor
                : PaintColor.tranColor,
            width: selected ? 2 : 1,
          )
          .make()
          .onInkTap(
            () => onSelected(paymentMethod),
          ),
    );
  }
}
