import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/constants/app_ui_settings.dart';
import 'package:fuodz/client/extensions/string.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/utils/utils.dart';
import 'package:fuodz/client/view_models/wallet.vm.dart';
import 'package:fuodz/widgets/busy_indicator.dart';
import 'package:fuodz/widgets/buttons/custom_button.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';

class WalletManagementView extends StatefulWidget {
  const WalletManagementView({
    this.viewmodel,
    Key? key,
  }) : super(key: key);

  final WalletViewModel? viewmodel;

  @override
  State<WalletManagementView> createState() => _WalletManagementViewState();
}

class _WalletManagementViewState extends State<WalletManagementView>
    with WidgetsBindingObserver {
  WalletViewModel? mViewmodel;
  @override
  void initState() {
    super.initState();

    mViewmodel = widget.viewmodel;
    mViewmodel ??= WalletViewModel(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      //
      mViewmodel?.initialise();
    });
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    super.dispose();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      mViewmodel?.initialise();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = Theme.of(context).cardColor;
    final textColor = Utils.textColorByColor(bgColor);
    //
    return ViewModelBuilder<WalletViewModel>.reactive(
      viewModelBuilder: () => mViewmodel!,
      disposeViewModel: widget.viewmodel == null,
      builder: (context, vm, child) {
        return StreamBuilder(
          stream: AuthServices.listenToAuthState(),
          builder: (ctx, snapshot) {
            //
            if (!snapshot.hasData) {
              return UiSpacer.emptySpace();
            }
            //view
            return CutCard(
              painter: CustomLawyerCard(), 
              child: VStack(
                [
                  //
                  Visibility(
                    visible: vm.isBusy,
                    child: BusyIndicator(),
                  ),

                  VStack(
                    [
                      //
                      "${AppStrings.currencySymbol} ${vm.wallet != null ? vm.wallet?.balance : 0.00}"
                          .currencyFormat()
                          .text
                          .color(PaintColor.textColor)
                          .xl3
                          .semiBold
                          .makeCentered(),
                      UiSpacer.verticalSpace(space: 5),
                      "Wallet Balance"
                          .tr()
                          .text
                          .color(PaintColor.textColor)
                          .makeCentered(),
                    ],
                  ),

                  UiSpacer.vSpace(10),
                  //buttons
                  Visibility(
                    visible: !vm.isBusy,
                    child: HStack(
                      [
                        //topup button
                        CustomButton(
                          shapeRadius: 12, 
                          onPressed: vm.showAmountEntry,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: HStack(
                              [
                                Icon(
                                  // Icons.add,
                                  Icons.add,
                                  color: PaintColor.iconColor2,
                                ).wh(24, 24),
                                UiSpacer.hSpace(5),
                                //
                                "Top-Up".tr().text.color(PaintColor.textColor).make(),
                              ],
                              crossAlignment: CrossAxisAlignment.center,
                              alignment: MainAxisAlignment.center,
                            ).py8(),
                          ),
                        ).expand(),
                        Visibility(
                          visible: AppUISettings.allowWalletTransfer,
                          child: UiSpacer.horizontalSpace(space: 5),
                        ),
                        //tranfer button
                        Visibility(
                          visible: AppUISettings.allowWalletTransfer,
                          child: CustomButton(
                            shapeRadius: 12,
                            onPressed: vm.showWalletTransferEntry,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: HStack(
                                [
                                  Icon(
                                    Icons.upload,
                                    color: PaintColor.iconColor2,
                                  ).wh(24, 24),
                                  UiSpacer.hSpace(5),
                                  //
                                  "SEND".tr().text.color(PaintColor.textColor).make(),
                                ],
                                crossAlignment: CrossAxisAlignment.center,
                                alignment: MainAxisAlignment.center,
                              ).py8(),
                            ),
                          ).expand(),
                        ),
                        Visibility(
                          visible: AppUISettings.allowWalletTransfer,
                          child: UiSpacer.horizontalSpace(space: 5),
                        ),
                        //tranfer button
                        Visibility(
                          visible: AppUISettings.allowWalletTransfer,
                          child: CustomButton(
                            color: Theme.of(context).cardColor,
                            shapeRadius: 12,
                            onPressed: vm.showMyWalletAddress,
                            loading: vm.busy(vm.showMyWalletAddress),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: HStack(
                                [
                                  Icon(
                                    Icons.download,
                                    color: PaintColor.iconColor2,
                                  ).wh(24, 24),
                                  UiSpacer.hSpace(5),
                                  //
                                  "RECEIVE".tr().text.color(PaintColor.textColor).make(),
                                ],
                                crossAlignment: CrossAxisAlignment.center,
                                alignment: MainAxisAlignment.center,
                              ).py8(),
                            ),
                          ).expand(),
                        ),
                      ],
                    ),
                  ),
                ],
              ).p12().box.make().wFull(context),
            );
          },
        );
      },
    );
  }
}
