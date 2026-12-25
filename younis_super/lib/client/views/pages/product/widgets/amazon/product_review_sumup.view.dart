import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/client/extensions/dynamic.dart';
import 'package:fuodz/client/models/product.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:intl/intl.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class ProductReviewSumupView extends StatelessWidget {
  const ProductReviewSumupView(this.product, {Key? key}) : super(key: key);
  final Product product;

  @override
  Widget build(BuildContext context) {
    return VStack(
      [
        //review summary
        "Customer reviews".tr().text.extraBold.xl2.make(),
        UiSpacer.vSpace(12),
        HStack(
          [
            VxRating(
              normalColor: PaintColor.PaintBlue,
              size: 20,
              maxRating: 5.0,
              value: product.rating ?? 0.0,
              isSelectable: false,
              onRatingUpdate: (value) {},
              selectionColor: PaintColor.PaintNeon,
            ),
            UiSpacer.hSpace(10),
            "%s out of %s"
                .tr()
                .fill([
                  double.parse((product.rating ?? 0).toStringAsExponential(1)),
                  5
                ])
                .text
                .color(Theme.of(context).textTheme.bodySmall!.color)
                .make(),
          ],
        ),
        UiSpacer.vSpace(8),
        "%s total rating"
            .tr()
            .fill([NumberFormat('#,###').format(product.reviewsCount)])
            .text
            .color(Theme.of(context).textTheme.bodySmall!.color)
            .make(),
      ],
    );
  }
}
