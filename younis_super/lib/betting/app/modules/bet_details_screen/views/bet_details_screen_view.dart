import 'package:fuodz/betting/utils/bet_words.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/spotify/utils/constant.dart';
import 'package:fuodz/spotify/utils/strings.dart';
import 'package:fuodz/spotify/utils/utils.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/utils/custom_textfield_widget.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../../../constants/elevated_button.dart';
import '../../../../utils/default_dialogue_widget.dart';
import '../../../components/custom_loading_overlay.dart';
import '../../../components/my_widgets_animator.dart';
import '../controllers/bet_details_sc_controller.dart';

class BetDetailsScreenView extends GetView<BetDetailsScreenController> {
  const BetDetailsScreenView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BetDetailsScreenController>(builder: (logic) {
      return MyWidgetsAnimator(
          apiCallStatus: logic.apiCallStatus,
          loadingWidget: () {
            return Scaffold(
              backgroundColor: PaintColor.bgColor,
              body: Center(child: getLoadingIndicator(msg: 'Loading Data')),
            );
          },
          errorWidget: () {
            return Scaffold(
              backgroundColor: PaintColor.bgColor,
              body: Center(child: getLoadingIndicator(msg: 'Please Try Again')),
            );
          },
          successWidget: () {
            return SafeArea(
              child: Scaffold(
                backgroundColor: PaintColor.bgColor,
                body: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: Get.width,
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: PaintColor.appBarColor,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () => Get.back(),
                              child: Icon(Icons.arrow_back,
                                  color: AppColor.shimmerBaseColor),
                            ),
                            Icon(Icons.search,
                                color: AppColor.shimmerBaseColor),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 20.0,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: CustomOutline(
                          child: Container(
                            padding: const EdgeInsets.all(10.0),
                            margin: const EdgeInsets.all(20.0),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Image.network(
                                            logic.match.imageUrlTeam1 ?? '',
                                            height: 60.0,
                                            width: 60.0,
                                          ),
                                          const SizedBox(
                                            height: 6.0,
                                          ),
                                          Text(
                                            logic.match.team1 ?? '',
                                            style: TextStyle(
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .color,
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            logic.match.cat?.name ?? '',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .color,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 6.0,
                                          ),
                                          Text(
                                            logic.match.event?.name ?? '',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .color,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 6.0,
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.circle,
                                                color: Colors.redAccent,
                                                size: 18.0,
                                              ),
                                              const SizedBox(
                                                width: 4.0,
                                              ),
                                              Text(
                                                timeLeft(logic.match.startDate, logic.match.endDate),
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium!
                                                      .color,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Image.network(
                                            logic.match.imageUrlTeam2 ?? '',
                                            height: 60.0,
                                            width: 60.0,
                                          ),
                                          const SizedBox(
                                            height: 6.0,
                                          ),
                                          Text(
                                            logic.match.team2 ?? '',
                                            style: TextStyle(
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .color,
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 10.0,
                                ),
                                GridView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: logic.match.options?.length ?? 0,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 3),
                                    itemBuilder: (_, i) {
                                      return Obx(() {
                                        return GestureDetector(
                                          onTap: () {
                                            logic.selectOdds(
                                                logic.match.questions!.first.id!
                                                    .toInt(),
                                                logic.match.options![i].id!
                                                    .toInt(),
                                                logic.match.questions!.first
                                                    .matchId!
                                                    .toInt(),
                                                logic.match.options![i].ratio2
                                                    .toDouble(),
                                                logic.match.options![i]
                                                    .optionName
                                                    .toString(),
                                                logic.match.options![i].betLimit
                                                    .toString());
                                          },
                                          child: Column(
                                            children: [
                                              Container(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 20.0,
                                                          right: 20.0,
                                                          top: 8.0,
                                                          bottom: 8.0),
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                        color: logic.optionId
                                                                    .value ==
                                                                logic
                                                                    .match
                                                                    .options![i]
                                                                    .id
                                                            ? Colors.white
                                                            : Colors
                                                                .transparent),
                                                  ),
                                                  child: Text(
                                                    '1 x ${logic.match.options?[i].ratio2}',
                                                    style: TextStyle(
                                                      color: Theme.of(context)
                                                          .textTheme
                                                          .bodyMedium!
                                                          .color,
                                                    ),
                                                  )),
                                              const SizedBox(
                                                height: 6.0,
                                              ),
                                              Text(
                                                logic.match.options?[i]
                                                        .optionName ??
                                                    '',
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium!
                                                      .color,
                                                ),
                                              )
                                            ],
                                          ),
                                        );
                                      });
                                    }),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 20.0,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 20.0),
                        child: Text(
                          'Bet Slip',
                          style: TextStyle(
                            color:
                                Theme.of(context).textTheme.bodyMedium!.color,
                          ),
                        ),
                      ),
                      Obx(() {
                        return Container(
                          padding: const EdgeInsets.all(10.0),
                          margin: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    logic.match.event?.name ?? '',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .color,
                                    ),
                                  ),
                                  Icon(
                                    Icons.close,
                                    color: AppColor.primaryColor,
                                  )
                                ],
                              ),
                              const SizedBox(
                                height: 6.0,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Match Result:',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .color,
                                    ),
                                  ),
                                  Text(
                                    logic.selectedOptions.value,
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .color,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 6.0,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${logic.match.team1 ?? ''} - ${logic.match.team2 ?? ''}: (Odds)',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .color,
                                    ),
                                  ),
                                  Text(
                                    '1 x ${logic.ratio.value}',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .color,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 6.0,
                              ),
                            ],
                          ),
                        ).visible(logic.showBetSlip.value);
                      }),
                      Padding(
                        padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                        child: CustomTextFieldWidget(
                            labelText: 'Enter Amount',
                            hintText: 'Enter Bet Amount',
                            textEditingController: logic.investAmountController,
                            textFieldType: TextFieldType.PHONE),
                      ),
                      Obx(() {
                        return Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Center(
                            child: Text(
                              maxStakeText(logic.betLimit.value),
                              style: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .color,
                              ),
                            ),
                          ),
                        );
                      }),
                      Padding(
                        padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                        child: WinText(amount: logic.investAmountController, ratio: logic.ratio),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomElevatedButton(
                              text: ' Predict Now',
                              onPressed: () async {
                                if (AuthServices.currentUser != null) {
                                  if (logic.profile.user!.balance!.toDouble() <
                                      logic.investAmountController.text
                                          .toDouble()) {
                                    showCustomDialogue(
                                      title: 'So Sorry!',
                                      description:
                                          'You do not have enough balance. Please make a deposit',
                                      icon: Icons.info_outline,
                                      onPressed: () {
                                        Get.back();
                                      },
                                      buttonText: 'Deposit Now',
                                    );
                                  } else {
                                    await logic.sendPrediction();
                                  }
                                } else {
                                  Utils.showToast(pleaselogin);
                                  Utils.openLogin(
                                      context: context,
                                      isHome: false,
                                      isReplace: false);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          });
    });
  }
}
