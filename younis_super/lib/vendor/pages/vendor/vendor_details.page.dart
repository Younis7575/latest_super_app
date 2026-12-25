import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/client/extensions/string.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/vendor/view_models/vendor_details.view_model.dart';
import 'package:fuodz/vendor/pages/vendor/widgets/request_payout.btn.dart';
import 'package:fuodz/vendor/pages/vendor/widgets/vendor_sales.chart.dart';
import 'package:fuodz/vendor/widgets/base.page.dart';
import 'package:fuodz/widgets/busy_indicator.dart';
import 'package:fuodz/vendor/widgets/buttons/custom_button.dart';
import 'package:fuodz/vendor/widgets/currency_hstack.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'widgets/document_request.view.dart';
import 'widgets/online_status.toggle.dart';
import 'widgets/vendor_profile.switch.dart';

class VendorDetailsPage extends StatefulWidget {
  const VendorDetailsPage({Key? key}) : super(key: key);

  @override
  _VendorDetailsPageState createState() => _VendorDetailsPageState();
}

class _VendorDetailsPageState extends State<VendorDetailsPage> {
  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<VendorDetailsViewModel>.reactive(
      viewModelBuilder: () => VendorDetailsViewModel(context),
      onViewModelReady: (vm) => vm.initialise(),
      builder: (context, vm, child) {
        return BasePage(
          body: SafeArea(
            child: SmartRefresher(
              enablePullDown: true,
              controller: vm.refreshController,
              onRefresh: () => vm.fetchVendorDetails(refresh: true),
              child: (vm.isBusy || vm.vendor == null)
                  ? BusyIndicator().centered()
                  :  
                      VStack(
                        [
                          "Vendor Details".tr().text.xl2.semiBold.make().p20(),
                          //vendor switcher
                          VendorProfileSwitcher(vm).px20(),
                          //
                          DocumentRequestView(),
                          //online status
                          OnlineStatusToggle(vm).px20(),
                      
                          //subscription section
                          VStack(
                            [
                              //subscription indicator
                      
                              Visibility(
                                visible: vm.vendor!.useSubscription,
                                child: HStack(
                                  [
                                    "Subscription Status"
                                        .tr()
                                        .text
                                        .medium
                                        .lg
                                        .make()
                                        .expand(),
                                    UiSpacer.hSpace(),
                                    ((vm.vendor!.hasSubscription)
                                            ? "Subscribed"
                                            : "No Subscription")
                                        .text
                                        .semiBold
                                        .xl
                                        .color((vm.vendor!.hasSubscription)
                                            ? AppColor.openColor
                                            : AppColor.closeColor)
                                        .make(),
                                  ],
                                ),
                              ),
                              UiSpacer.vSpace(6),
                              //subscription payment indicator
                              Visibility(
                                visible: (vm.vendor!.useSubscription) &&
                                    !(vm.vendor!.hasSubscription),
                                child: HStack(
                                  [
                                    "Your subscription has expired"
                                        .tr()
                                        .text
                                        .lg
                                        .white
                                        .make()
                                        .expand(),
                                    CustomButton(
                                      child: "Subscribe"
                                          .tr()
                                          .text
                                          .xl
                                          .medium
                                          .color(Colors.red.shade400)
                                          .makeCentered(),
                                      color: Colors.white,
                                      onPressed: vm.openSubscriptionPage,
                                    ),
                                  ],
                                )
                                    .p8()
                                    .box
                                    .color(Colors.red.shade400)
                                    // .roundedSM
                                    .make()
                                    .wFull(context),
                              ),
                            ],
                          ).px20().py12(),
                      
                          //
                          VStack(
                            [
                              // transactions/orders stats
                              VendorSalesChart(vm: vm),
                              //total orders
                              SizedBox(height: 10,),
                              CustomOutline( 
                                child: HStack(
                                  [
                                    //
                                    "Total Orders"
                                        .tr()
                                        .text
                                        .lg
                                        .white
                                        .make()
                                        .expand(),
                                    UiSpacer.horizontalSpace(),
                                    "${(vm.totalOrders)}"
                                        .text
                                        .xl
                                        .semiBold
                                        .white
                                        .make(),
                                  ],
                                )
                                    .p20()
                                    .box 
                                    .make()
                                    .py16(),
                              ),
                      
                              ////earnings
                              SizedBox(
                                height: 10,
                              ),
                      
                              CustomOutline( 
                                child: HStack(
                                  [
                                    //
                                    "Total Earnings \n(Currently)"
                                        .tr()
                                        .text
                                        .lg
                                        .white
                                        .make()
                                        .expand(),
                                    UiSpacer.horizontalSpace(),
                                    CurrencyHStack(
                                      [
                                        "${vm.currencySymbol} "
                                            .text
                                            .xl
                                            .semiBold
                                            .white
                                            .make(),
                                        "${vm.totalEarning.currencyValueFormat()} "
                                            .text
                                            .xl
                                            .semiBold
                                            .white
                                            .make(),
                                      ],
                                    ),
                                  ],
                                )
                                    .p20()
                                    .box 
                                    .make(),
                              ),
                               SizedBox(
                                height: 10,
                              ),
                              //request payout
                              RequestPayoutButton(vm: vm),
                      
                              //vendor details
                              CutCard( 
                                painter: CustomLawyerCard(),
                                child: VStack(
                                  [
                                    //name
                                    "Name".tr().text.lg.make(),
                                    "${vm.vendor?.name}"
                                        .text
                                        .xl
                                        .semiBold
                                        .make()
                                        .pOnly(bottom: Vx.dp12),
                                    // address
                                    "Address".tr().text.lg.make(),
                                    "${vm.vendor?.address ?? ''}"
                                        .text
                                        .xl
                                        .semiBold
                                        .make()
                                        .pOnly(bottom: Vx.dp12),
                                  ],
                                )
                                    .p20()
                                    .box 
                                    .make()
                                    .wFull(context)
                                    .pOnly(top: Vx.dp12, bottom: Vx.dp32),
                              ),
                               SizedBox(
                                height: 30,
                              ),
                            ],
                          ).px20(),
                        ],
                      ).scrollVertical(),
                 
            ),
          ),
        );
      },
    );
  }

  //
  //
}
