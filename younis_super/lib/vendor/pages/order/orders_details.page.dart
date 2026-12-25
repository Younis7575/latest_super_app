import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_ui_settings.dart';
import 'package:fuodz/client/extensions/string.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/utils/utils.dart';
import 'package:fuodz/vendor/models/order.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/vendor/view_models/order_details.vm.dart';
import 'package:fuodz/vendor/pages/order/widgets/order_actions.dart';
import 'package:fuodz/vendor/pages/order/widgets/order_address.view.dart';
import 'package:fuodz/vendor/pages/order/widgets/order_attachment.view.dart';
import 'package:fuodz/vendor/pages/order/widgets/order_details_items.view.dart';
import 'package:fuodz/vendor/pages/order/widgets/order_status.view.dart';
import 'package:fuodz/vendor/widgets/base.page.dart';
import 'package:fuodz/vendor/widgets/buttons/custom_button.dart';
import 'package:fuodz/vendor/widgets/cards/order_summary.dart';
import 'package:fuodz/vendor/widgets/currency_hstack.dart';
import 'package:fuodz/vendor/widgets/states/custom_loading.state.dart';
import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

class VendorOrderDetailsPage extends StatelessWidget {
  const VendorOrderDetailsPage({
    required this.order,
    Key? key,
  }) : super(key: key);

  //
  final Order order;

  @override
  Widget build(BuildContext context) {
    //
    return ViewModelBuilder<OrderDetailsViewModel>.reactive(
      viewModelBuilder: () => OrderDetailsViewModel(context, order),
      onViewModelReady: (vm) => vm.initialise(),
      builder: (context, vm, child) {
        return BasePage(
          title: "Check Your Order",
          showAppBar: true,
          showLeadingAction: true,
          elevation: 0,
          onBackPressed: vm.onBackPressed,
          isLoading: vm.isBusy,

          body: CustomLoadingStateView(
            loading: vm.isBusy,
            child: VStack(
              [
                //intro
                //code& price
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: CutCard(
                    painter: RectangleCard(), 
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: VxBox(
                        child: HStack(
                          [
                            VStack(
                              [
                                "Order Details"
                                    .tr()
                                    .text
                                    .color(Theme.of(context).textTheme.bodyMedium!.color)
                                    .semiBold
                                    .xl3
                                    .make(),
                                UiSpacer.vSpace(5),
                                //
                                "#${vm.order.code}"
                                    .text
                                    .color(Theme.of(context).textTheme.bodyMedium!.color)
                                    .semiBold
                                    .medium
                                    .xl
                                    .make(),
                              ],
                            ).expand(),
                            UiSpacer.hSpace(),
                            //total amount
                            CurrencyHStack(
                              [
                                AppStrings.currencySymbol.text
                                    .color(Theme.of(context).textTheme.bodyMedium!.color)
                                    .medium
                                    .xl
                                    .make()
                                    .px4(),
                                (vm.order.total ?? 0.00)
                                    .currencyValueFormat()
                                    .text
                                    .color(Theme.of(context).textTheme.bodyMedium!.color)
                                    .semiBold
                                    .xl3
                                    .make(),
                              ],
                            ),
                          ],
                        ).pOnly(bottom: 10),
                      )
                          .p20 
                          .make()
                          .wFull(context),
                    ),
                  ),
                ),

                VStack(
                  [
                    //status
                    orderSection(OrderStatusView(vm), context),
                
                    // either products/package details
                    orderSection(
                      OrderDetailsItemsView(vm),
                      context,
                    ),
                
                    //attachements
                    Visibility(
                      visible: vm.order.attachments != null &&
                          vm.order.attachments!.isNotEmpty,
                      child: orderSection(
                        OrderAttachmentView(vm),
                        context,
                      ),
                    ),
                
                    //show package delivery addresses
                    orderSection(OrderAddressView(vm), context),
                
                    //driver
                    Visibility(
                      visible: vm.order.driver != null,
                      child: orderSection(
                        VStack(
                          [
                            HStack(
                              [
                                //
                                Container(
                                  color: Colors.redAccent,
                                  child: VStack(
                                    [
                                      "Driver".tr().text.gray500.medium.sm.make(),
                                      (vm.order.driver?.name ?? "")
                                          .text
                                          .medium
                                          .color(Theme.of(context).textTheme.bodyMedium!.color)
                                          .xl
                                          .make()
                                          .pOnly(bottom: Vx.dp20),
                                    ],
                                  ).expand(),
                                ),
                                //call
                                Visibility(
                                  visible: AppUISettings.canCallDriver,
                                  child: CustomButton(
                                    icon: Icons.phone,
                                    iconColor: Colors.white,
                                    color: AppColor.primaryColor,
                                    shapeRadius: Vx.dp20,
                                    onPressed: vm.callDriver,
                                  ).wh(Vx.dp64, Vx.dp40).p12(),
                                ),
                              ],
                            ),
                
                            //chat
                            Visibility(
                              visible: vm.order.canChatDriver &&
                                  AppUISettings.canDriverChat,
                              child: CustomButton(
                                icon: Icons.chat,
                                iconColor: Colors.white,
                                title: "Chat with driver".tr(),
                                color: AppColor.primaryColor,
                                onPressed: vm.chatDriver,
                              ).h(Vx.dp48).pOnly(top: Vx.dp12, bottom: Vx.dp20),
                            ),
                          ],
                        ),
                        context,
                      ),
                    ),
                
                    //customer
                    orderSection(
                      VStack(
                        [
                          HStack(
                            [
                              //
                              VStack(
                                [
                                  "Customer".tr().text.gray500.medium.sm.make(),
                                  vm.order.user.name.text.medium.xl.make(),
                                ],
                              ).expand(),
                              //call
                
                              Visibility(
                                visible: vm.order.canChatCustomer &&
                                    AppUISettings.canCallDriver,
                                child: CustomButton(
                                  icon: Icons.phone,
                                  iconColor: Colors.white,
                                  color: AppColor.primaryColor,
                                  shapeRadius: Vx.dp20,
                                  onPressed: vm.callCustomer,
                                ).wh(Vx.dp64, Vx.dp40).p12(),
                              ),
                            ],
                          ),
                          //chat btn
                          Visibility(
                            visible: vm.order.canChatCustomer &&
                                AppUISettings.canCustomerChat,
                            child: CustomButton( 
                              icon: Icons.chat,
                              iconColor: Colors.white,
                              title: "Chat with customer".tr(),
                              color: AppColor.primaryColor,
                              onPressed: vm.chatCustomer,
                            ).h(Vx.dp48).pOnly(top: Vx.dp12, bottom: Vx.dp20),
                          ),
                        ],
                      ),
                      context,
                    ),
           
                    orderSection(
                      VStack(
                        [
                          "Note".tr().text.medium.sm.make(),
                          (vm.order.note).text.medium.xl.italic.make(),
                        ],
                      ),
                      context,
                    ),
                
                    // UiSpacer.verticalSpace(),
                
                    //order summary
                    orderSection(
                      OrderSummary(
                        subTotal: vm.order.subTotal,
                        driverTrip: vm.order.tip,
                        discount: vm.order.discount,
                        deliveryFee: vm.order.deliveryFee,
                        tax: vm.order.tax,
                        vendorTax: vm.order.taxRate.toString(),
                        total: vm.order.total,
                        fees: vm.order.fees ?? [],
                      ),
                      context,
                    ),
                  ],
                ).p12().pOnly(bottom: context.percentHeight * 20),
              ],
            ).scrollVertical().box.make(),
          ),

          //fab printing

          //bottomsheet
          bottomSheet: vm.order.canShowActions
              ? OrderActions(
                  order: vm.order,
                  canChatCustomer: vm.order.canChatCustomer,
                  busy: vm.isBusy || vm.busy(vm.order),
                  onEditPressed: vm.changeOrderStatus,
                  onAssignPressed: vm.assignOrder,
                  onCancelledPressed: vm.processOrderCancellation,
                  onAcceptPressed: () => vm.processStatusUpdate('preparing'),
                )
              : null,
        );
      },
    );
  }

  Widget orderSection(Widget child, BuildContext context) {
    return child
        .wFull(context)
        .box 
        .p12 
        .make()
        .pOnly(bottom: 12);
  }
}
