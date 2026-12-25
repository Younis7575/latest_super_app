import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/client/models/delivery_address.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/widgets/cards/custom.visibility.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';




// class DeliveryAddressListItem extends StatelessWidget {
//   const DeliveryAddressListItem({
//     required this.deliveryAddress,
//     this.onEditPressed,
//     this.onDeletePressed,
//     this.action = true,
//     this.border = true,
//     this.borderColor,
//     this.showDefault = true,
//     Key? key,
//   }) : super(key: key);
//
//   final DeliveryAddress deliveryAddress;
//   final Function? onEditPressed;
//   final Function? onDeletePressed;
//   final bool action;
//   final bool border;
//   final bool showDefault;
//   final Color? borderColor;
//   @override
//   Widget build(BuildContext context) {
//     return VStack(
//       [
//         //
//         HStack(
//           [
//             //
//             CustomOutline(
//               child: Padding(
//                 padding: const EdgeInsets.all(30),
//                 child: VStack(
//                   [
//                     "${deliveryAddress.name}".text.semiBold.lg.make(),
//                     "${deliveryAddress.address}"
//                         .text
//                         .sm
//                         .maxLines(3)
//                         .overflow(TextOverflow.ellipsis)
//                         .make(),
//                     "${deliveryAddress.description}".text.sm.make(),
//                     (deliveryAddress.defaultDeliveryAddress && showDefault)
//                         ? "Default"
//                             .tr()
//                             .text
//                             .xs
//                             .italic
//                             .maxLines(1)
//                             .overflow(TextOverflow.ellipsis)
//                             .make()
//                         : UiSpacer.emptySpace(),
//                   ],
//                 ).p12().expand(),
//               ),
//             ),
//             //
//             this.action
//                 ? VStack(
//                   [
//                     //delete icon
//                     Icon(
//                       Icons.delete,
//                       size: 16,
//                       color: Colors.white,
//                     )
//                         .wFull(context)
//                         .onInkTap(
//                           this.onDeletePressed != null
//                               ? () => this.onDeletePressed!()
//                               : () {},
//                         )
//                         .py12()
//                         .box
//                         .color(PaintColor.PaintNeon)
//                         .make(),
//                     SizedBox(
//                       height: 2,
//                     ),
//                     //edit icon
//                     Icon(
//                       Icons.edit,
//                       size: 16,
//                       color: Colors.white,
//                     )
//                         .wFull(context)
//                         .onInkTap(
//                           this.onEditPressed != null
//                               ? () => this.onEditPressed!()
//                               : () {},
//                         )
//                         .py12()
//                         .box
//                         .color(PaintColor.PaintNeon)
//                         .make(),
//                   ],
//                   axisSize: MainAxisSize.max,
//                   // crossAlignment: CrossAxisAlignment.center,
//                 ).w(context.percentWidth * 15)
//                 : UiSpacer.emptySpace(),
//           ],
//         )
//             .box
//             // .// roundedSM
//             .clip(Clip.antiAlias)
//             // .border(
//             //   color: borderColor != null
//             //       ? borderColor!
//             //       : (border ? context.primaryColor : Colors.transparent),
//             //   width: border ? 1 : 0,
//             // )
//             .make(),
//
//         //
//         //can deliver
//         CustomVisibilty(
//           visible: deliveryAddress.can_deliver != null &&
//               !(deliveryAddress.can_deliver ?? true),
//           child: "Vendor does not service this location"
//               .tr()
//               .text
//               .red500
//               .xs
//               .thin
//               .make()
//               .px12()
//               .py2(),
//         ),
//       ],
//     );
//   }
// }


class DeliveryAddressListItem extends StatelessWidget {
  const DeliveryAddressListItem({
    required this.deliveryAddress,
    this.onEditPressed,
    this.onDeletePressed,
    this.action = true,
    this.border = true,
    this.borderColor,
    this.showDefault = true,
    Key? key,
  }) : super(key: key);

  final DeliveryAddress deliveryAddress;
  final Function? onEditPressed;
  final Function? onDeletePressed;
  final bool action;
  final bool border;
  final bool showDefault;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Set constraints to the overall container
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.5, // Set max height for scrolling area
      ),
      child: SingleChildScrollView(  // Wrap the entire content to make it scrollable
        child: VStack(
          [
            // HStack with scrollable content
            HStack(
              [
                CutCard(
                  painter: RectangleCard(),
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: VStack(
                      [
                        "${deliveryAddress.name}".text.semiBold.lg.make(),
                        "${deliveryAddress.address}"
                            .text
                            .sm
                            .maxLines(3)
                            .overflow(TextOverflow.ellipsis)
                            .make(),
                        "${deliveryAddress.description}".text.sm.make(),
                        (deliveryAddress.defaultDeliveryAddress && showDefault)
                            ? "Default"
                            .tr()
                            .text
                            .xs
                            .italic
                            .maxLines(1)
                            .overflow(TextOverflow.ellipsis)
                            .make()
                            : UiSpacer.emptySpace(),
                      ],
                    ).p12(),
                  ),
                ).expand(), // Expand this container
                this.action
                    ? VStack(
                  [
                    // Delete icon
                    Icon(
                      Icons.delete,
                      size: 16,
                      color: Colors.white,
                    )
                        .wFull(context)
                        .onInkTap(
                      this.onDeletePressed != null
                          ? () => this.onDeletePressed!()
                          : () {},
                    )
                        .py12()
                        .box
                        .color(PaintColor.PaintNeon)
                        .make(),
                    SizedBox(
                      height: 2,
                    ),
                    // Edit icon
                    Icon(
                      Icons.edit,
                      size: 16,
                      color: Colors.white,
                    )
                        .wFull(context)
                        .onInkTap(
                      this.onEditPressed != null
                          ? () => this.onEditPressed!()
                          : () {},
                    )
                        .py12()
                        .box
                        .color(PaintColor.PaintNeon)
                        .make(),
                  ],
                  axisSize: MainAxisSize.max,
                ).w(context.percentWidth * 15)
                    : UiSpacer.emptySpace(),
              ],
            )
                .box
                .clip(Clip.antiAlias)
                .make(),

            // Display "cannot deliver" warning if applicable
            CustomVisibilty(
              visible: deliveryAddress.can_deliver != null &&
                  !(deliveryAddress.can_deliver ?? true),
              child: "Vendor does not service this location"
                  .tr()
                  .text
                  .red500
                  .xs
                  .thin
                  .make()
                  .px12()
                  .py2(),
            ),
          ],
        ),
      ),
    );
  }
}


