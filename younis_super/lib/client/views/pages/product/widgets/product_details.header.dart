import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/client/extensions/dynamic.dart';
import 'package:fuodz/client/extensions/string.dart';
import 'package:fuodz/client/models/product.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/widgets/cards/custom.visibility.dart';
import 'package:fuodz/widgets/currency_hstack.dart';
import 'package:fuodz/widgets/tags/product_tags.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class ProductDetailsHeader extends StatelessWidget {
  const ProductDetailsHeader({
    required this.product,
    this.showVendor = true,
    Key? key,
  }) : super(key: key);

  final Product product;
  final bool showVendor;

  @override
  Widget build(BuildContext context) {
    //
    final currencySymbol = AppStrings.currencySymbol;

    return VStack(
      [
        //product name, vendor name, and price
        HStack(
          [
            //name
            VStack(
              [
                //product name
                product.name.text.xl.semiBold.make(),
                //vendor name
                CustomVisibilty(
                  visible: showVendor,
                  child: product.vendor.name.text.lg.medium.make(),
                ),
              ],
            ).expand(),

            //price
            VStack(
              [
                //price
                CurrencyHStack(
                  [
                    currencySymbol.text.lg.bold.make(),
                    (product.showDiscount
                            ? product.discountPrice.currencyValueFormat()
                            : product.price.currencyValueFormat())
                        .text
                        .xl2
                        .bold
                        .make(),
                  ],
                  crossAlignment: CrossAxisAlignment.end,
                ),
                //discount
                CustomVisibilty(
                  visible: product.showDiscount,
                  child: CurrencyHStack(
                    [
                      currencySymbol.text.lineThrough.xs.make(),
                      product.price
                          .currencyValueFormat()
                          .text
                          .lineThrough
                          .lg
                          .medium
                          .make(),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),

        //product size details and more
        HStack(
          [
            //deliverable or not
            (product.canBeDelivered
                    ? "Deliverable".tr()
                    : "Not Deliverable".tr())
                .text
                .white
                .sm
                .make()
                .py4()
                .px8()
                .box
                .make(),

            //
            UiSpacer.expandedSpace(),

      //       //size
      //       CustomOutline(
      // //         size: const Size(150, 150),
      // // painter: PaintCard(context),
      //         child: CustomVisibilty(
      //           visible: !product.capacity.isEmptyOrNull &&
      //               !product.unit.isEmptyOrNull,
      //           child: "${product.capacity} ${product.unit}"
      //               .text
      //               .sm
      //               .color(AppColor.shimmerBaseColor)
      //               .make()
      //               .py4()
      //               .px8()
      //               .box
      //               .make()
      //               .pOnly(right: Vx.dp12),
      //         ),
      //       ),

            //package items
      //       CustomOutline(
      //        //         size: const Size(150, 150),
      // // painter: PaintCard(context),
      //         child: CustomVisibilty(
      //           visible: product.packageCount != null,
      //           child: "%s Items"
      //               .tr()
      //               .fill(["${product.packageCount}"])
      //               .text
      //               .sm
      //               .color(AppColor.shimmerBaseColor)
      //               .make()
      //               .py4()
      //               .px8()
      //               .box 
      //               .make(),
      //         ),
      //       ),
          ],
        ).pOnly(top: Vx.dp10),

        //
        10.heightBox,
        ProductTags(product),
      ],
    ).px20().py12();
  }
}
