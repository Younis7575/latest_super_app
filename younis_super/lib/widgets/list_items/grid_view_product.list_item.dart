import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/client/extensions/string.dart';
import 'package:fuodz/client/models/product.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/utils/utils.dart';
import 'package:fuodz/widgets/currency_hstack.dart';
import 'package:fuodz/widgets/custom_image.view.dart';
import 'package:fuodz/widgets/states/product_stock.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../constants/ui_data/square_card.dart';

class GridViewProductListItem extends StatelessWidget {
  const GridViewProductListItem({
    required this.product,
    required this.onPressed,
    required this.qtyUpdated,
    this.showStepper = false,
    Key? key,
  }) : super(key: key);

  final Function(Product) onPressed;
  final Function(Product, int) qtyUpdated;
  final Product product;
  final bool showStepper;
  @override
  Widget build(BuildContext context) {
    return CutCard(
      painter: SquareCard(),
      child: VStack(
        [
          //
          //product image
          Stack(
            children: [
              //
              Hero(
                tag: product.heroTag ?? product.id,
                child: CustomImage(
                  imageUrl: product.photo,
                  boxFit: BoxFit.cover,
                  width: double.infinity,
                  height: Vx.dp64 * 1.2,
                ),
              ),
              //
              //price tag
              Positioned(
                left: !Utils.isArabic ? 10 : null,
                right: !Utils.isArabic ? null : 10,
                child: Visibility(
                  visible: product.showDiscount,
                  child: VxBox(
                    child: "-${product.discountPercentage}%"
                        .text
                        .xs
                        .semiBold
                        .white
                        .make(),
                  ).p4.color(Colors.red).make(),
                ),
              ),
            ],
          ),

          //
          VStack(
            [
              product.name.text.semiBold
                  .size(11)
                  .minFontSize(10)
                  .maxLines(1)
                  .overflow(TextOverflow.ellipsis)
                  .color(PaintColor.textColor)
                  .make(),
              product.vendor.name.text.xs
                  .maxLines(1)
                  .color(PaintColor.textColor)
                  .overflow(TextOverflow.ellipsis)
                  .make(),

              //
              HStack(
                [
                  //price
                  CurrencyHStack(
                    [
                      AppStrings.currencySymbol.text.xs.make(),
                      " ".text.make(),
                      product.sellPrice
                          .currencyValueFormat()
                          .text
                          .sm
                          .color(PaintColor.textColor)
                          .semiBold
                          .make(),
                    ],
                  ).expand(),
                  //plus/min icon here
                  showStepper
                      ? ProductStockState(product, qtyUpdated: qtyUpdated)
                      : UiSpacer.emptySpace(),
                ],
              ),
            ],
          ).p8(),
        ],
      ).material(color: Colors.transparent).box.make().onInkTap(
            () => this.onPressed(this.product),
          ),
    );
  }
}
