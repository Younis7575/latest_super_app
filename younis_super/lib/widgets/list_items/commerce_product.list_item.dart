import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/extensions/string.dart';
import 'package:fuodz/client/models/product.dart';
import 'package:fuodz/client/views/pages/product/amazon_styled_commerce_product_details.page.dart';
import 'package:fuodz/constants/ui_data/custom_category_card.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
//
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
// import 'package:fuodz/client/views/pages/product/commerce_product_details.page.dart';
import 'package:fuodz/widgets/cards/custom.visibility.dart';
import 'package:fuodz/widgets/currency_hstack.dart';
import 'package:fuodz/widgets/custom_image.view.dart';
import 'package:fuodz/widgets/tags/fav.positioned.dart';
import 'package:fuodz/widgets/tags/product_tags.dart';
import 'package:velocity_x/velocity_x.dart';

class CommerceProductListItem extends StatelessWidget {
  const CommerceProductListItem(
    this.product, {
    this.height,
    this.boxFit,
    this.width,
    Key? key,
  }) : super(key: key);

  final Product product;
  final double? height;
  final double? width;
  final BoxFit? boxFit;

  @override
  Widget build(BuildContext context) {
    return CutCard(
      painter: CustomCategoryCard(),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: VStack(
          [
            //image and fav icon
            Stack(
              children: [
                // Product image
                CustomImage(
                  imageUrl: "${product.photo}",
                  width: double.infinity,
                  height: 50,
                  boxFit: boxFit ?? BoxFit.contain,
                ).box.slate100.color(PaintColor.tranColor).make(),

                // Fav icon
                // Positioned(
                //   top: 35, // Adjust to match your design
                //   right: 0, // Adjust to match your design
                  // child:
                   FavPositiedView(product),
                // ),
              ],
            ),

            VStack(
              [
                // Name with horizontal scroll
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Container(
                    child: "${product.name}"
                        .text
                        .medium
                        .size(14)
                        .maxLines(1) // Ensure it stays on one line
                        .minFontSize(14)
                        .maxFontSize(14)
                        .overflow(
                            TextOverflow.visible) // Allow text to overflow
                        .make(),
                  ),
                ),

                // Wrap with vendor name (if needed)
                // "${product.vendor.name}".text.make(),

                // Price
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Price
                    CurrencyHStack(
                      [
                        AppStrings.currencySymbol.text.base.semiBold.make(),
                        product.sellPrice
                            .currencyValueFormat()
                            .text
                            .base
                            .bold
                            .make(),
                      ],
                      crossAlignment: CrossAxisAlignment.end,
                    ),
                    // Discount
                    CustomVisibilty(
                      visible: product.showDiscount,
                      child: CurrencyHStack(
                        [
                          AppStrings.currencySymbol.text.lineThrough.xs.make(),
                          product.price
                              .currencyValueFormat()
                              .text
                              .lineThrough
                              .xs
                              .medium
                              .make(),
                        ],
                      ).px4(),
                    ),
                  ],
                ),
              ],
            ).p8(),
            ProductTags(product),
          ],
        )
            .onInkTap(
              () => openProductDetailsPage(context, product),
            )
            // .material(color: Theme.of(context).primaryColor)
            .box
            .clip(Clip.antiAlias)
            .make(),
      ),
    );
  }

  openProductDetailsPage(BuildContext context, product) {
    context.push(
      (context) => AmazonStyledCommerceProductDetailsPage(product: product),
    );
  }
}
