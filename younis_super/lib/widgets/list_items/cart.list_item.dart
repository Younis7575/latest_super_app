import 'package:flutter/material.dart';
import 'package:fuodz/client/extensions/string.dart';
import 'package:fuodz/client/models/cart.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/widgets/buttons/qty_stepper.dart';
import 'package:fuodz/widgets/custom_image.view.dart';
import 'package:velocity_x/velocity_x.dart';

class CartListItem extends StatelessWidget {
  const CartListItem(
    this.cart, {
    required this.onQuantityChange,
    this.deleteCartItem,
    Key? key,
  }) : super(key: key);

  final Cart cart;
  final Function(int) onQuantityChange;
  final Function? deleteCartItem;

  @override
  Widget build(BuildContext context) {
    //
    final currencySymbol = AppStrings.currencySymbol;

    return Stack(
      children: [
        CustomOutline( 
          child: HStack(
            [
              //
              //PRODUCT IMAGE
              CustomImage(
                imageUrl: cart.product!.photo,
                width: context.percentWidth * 18,
                height: context.percentWidth * 18,
              ).box.clip(Clip.antiAlias).make(),
              
              //
              UiSpacer.hSpace(10),
              VStack(
                [
                  //product name
                  "${cart.product?.name}"
                      .text
                      .medium
                      .lg
                      .maxLines(2)
                      .ellipsis
                      .make(),
                  UiSpacer.vSpace(10),
                  //product options
                  if (cart.optionsSentence.isNotEmpty)
                    cart.optionsSentence.text.sm.gray600.make(),
                  if (cart.optionsSentence.isNotEmpty) UiSpacer.vSpace(5),
              
                  //
                  //price and qty
                  HStack(
                    [
                      //cart item price
                      ("$currencySymbol" +
                              "${cart.price ?? cart.product!.sellPrice}")
                          .currencyFormat()
                          .text
                          .semiBold
                          .lg
                          .make(),
                      10.widthBox.expand(),
                      //qty stepper
                      SizedBox(
                        height: 35,
                        child: FittedBox(
                          child: QtyStepper(
                            defaultValue: cart.selectedQty ?? 1,
                            min: 1,
                            max: cart.product?.availableQty ?? 20,
                            disableInput: true,
                            onChange: onQuantityChange,
                          )
                              .box 
                              .clip(Clip.antiAlias)
                              .outerShadow
                              .make(),
                        ),
                      ),
                    ],
                    crossAlignment: CrossAxisAlignment.center,
                  ),
                ],
              ).expand(),
            ],
            alignment: MainAxisAlignment.start,
            crossAlignment: CrossAxisAlignment.start,
          ).p12().box.outerShadowSm 
          .make(),
        ),
    
        //
        //delete icon
        Icon(
          Icons.close,
          size: 16,
          color: Colors.white,
        )
            .p8()
            .onInkTap(
              this.deleteCartItem != null ? () => this.deleteCartItem!() : null,
            )
            .box
            // .// roundedSM
            // .color(Theme.of(context).primaryColor)
            .make()
            .positioned(
              top: 0,
              left: 0,
            ),
      ],
    );
  }
}
