import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/client/extensions/dynamic.dart';
import 'package:fuodz/client/extensions/string.dart';
import 'package:fuodz/client/models/order.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/widgets/buttons/custom_button.dart';
import 'package:jiffy/jiffy.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class OrderListItem extends StatelessWidget {
  const OrderListItem({
    required this.order,
    required this.onPayPressed,
    required this.orderPressed,
    Key? key,
  }) : super(key: key);

  final Order order;
  final Function onPayPressed;
  final Function orderPressed;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CutCard(
        painter: CustomLawyerCard(),
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: VStack(
            [
              HStack(
                [
                  //
                  VStack(
                    [
                      //
                      HStack(
                        [
                          "#${order.code}"
                              .text
                              .color(Theme.of(context).textTheme.bodyMedium!.color)
                              .medium
                              .make()
                              .expand(),
                          "${AppStrings.currencySymbol} ${order.total}"
                              .currencyFormat()
                              .text
                              .lg
                              .color(Theme.of(context).textTheme.bodyMedium!.color)
                              .semiBold
                              .make(),
                        ],
                      ),
                      Divider(
                        height: 4,
                        color: Theme.of(context).primaryColor,
                      ),

                      //
                      (order.vendor?.name ?? "")
                          .text
                          .color(Theme.of(context).textTheme.bodyMedium!.color)
                          .lg
                          .medium
                          .make()
                          .py4(),
                      //amount and total products
                      HStack(
                        [
                          (order.isPackageDelivery
                              ? order.packageType?.name
                              : order.isSerice
                              ? "${order.orderService?.service?.category?.name}"
                              : "%s Product(s)"
                              .tr()
                              .fill([order.orderProducts?.length ?? 0]))!
                              .text
                              .medium
                              .color(Theme.of(context).textTheme.bodyMedium!.color)
                              .make()
                              .expand(),
                          "${order.isPaymentPending ? 'pending': 'successful'}"
                              .tr()
                              .capitalized
                              .text
                              .color(Theme.of(context).textTheme.bodyMedium!.color)
                              .medium
                              .make(),
                        ],
                      ),
                      //time & status
                      HStack(
                        [
                          //time
                          Visibility(
                            visible: order.paymentMethod != null,
                            child: "${order.paymentMethod?.name}"
                                .text
                                .color(Theme.of(context).textTheme.bodyMedium!.color)
                                .medium
                                .make(),
                          ).expand(),
                          VxTextBuilder(Jiffy(order.createdAt).format('dd E, MMM y'))
                              .sm
                              .color(Theme.of(context).textTheme.bodyMedium!.color)
                              .make(),
                          //EEEE dd MMM yyyy
                        ],
                      ),
                    ],
                  ).p12().expand(),
                ],
              ),

              //
              //payment is pending
              order.isPaymentPending
                  ? CustomButton(
                title: "PAY FOR ORDER".tr(),
                titleStyle: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color),
                icon: Icons.credit_card,
                iconSize: 18,
                onPressed: onPayPressed,
              )
                  : UiSpacer.emptySpace(),
            ],
          )
              .box
              .color(Colors.transparent)
              .make()
              .onInkTap(() => orderPressed()),
        ),
      ),
    );
  }
}