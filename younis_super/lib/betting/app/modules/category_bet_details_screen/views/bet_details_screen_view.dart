import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/betting/utils/bet_words.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/utils/custom_textfield_widget.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../../../constants/app_text_styles.dart';
import '../../../../utils/default_dialogue_widget.dart';
import '../../../components/custom_loading_overlay.dart';
import '../../../components/my_widgets_animator.dart';
import '../controllers/betDetcontroller.dart';

class CategoryBetDetailsScreenView
    extends GetView<CategoryBetDetailsScreenController> {
  const CategoryBetDetailsScreenView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CategoryBetDetailsScreenController>(builder: (logic) {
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
                            color: Theme.of(context).primaryColor),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () => Get.back(),
                              child: Icon(
                                Icons.arrow_back,
                                color: AppColor.shimmerBaseColor
                              ),
                            ),

                            Icon(
                              Icons.search,
                              color: AppColor.shimmerBaseColor
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 20.0,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: CutCard(
                          painter: CustomLawyerCard(), 
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                                            style: AppTextStyle.head2TextStyle(
                                                context),
                                          )
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            logic.match.cat?.name ?? '',
                                            textAlign: TextAlign.center,
                                            style: AppTextStyle.head5TextStyle(
                                                context),
                                          ),
                                          const SizedBox(
                                            height: 6.0,
                                          ),
                                          Text(
                                            logic.match.event?.name ?? '',
                                            textAlign: TextAlign.center,
                                            style: AppTextStyle.head3TextStyle(
                                                context),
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
                                                style: AppTextStyle.head3TextStyle(
                                                    context),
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
                                            style: AppTextStyle.head2TextStyle(
                                                context),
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
                                    physics: const NeverScrollableScrollPhysics(),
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
                                                logic.match.options![i].id!.toInt(),
                                                logic
                                                    .match.questions!.first.matchId!
                                                    .toInt(),
                                                logic.match.options![i].ratio2
                                                    .toDouble(),
                                                logic.match.options![i].optionName
                                                    .toString(),
                                                logic.match.options![i].betLimit
                                                    .toString());
                                          },
                                          child: Column(
                                            children: [
                                              Container(
                                                  padding: const EdgeInsets.only(
                                                      left: 20.0,
                                                      right: 20.0,
                                                      top: 8.0,
                                                      bottom: 8.0),
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                        color: logic.optionId
                                                                    .value ==
                                                                logic.match
                                                                    .options![i].id
                                                            ? Colors.white
                                                            : Colors.transparent),
                                                  ),
                                                  child: Text(
                                                    '1 x ${logic.match.options?[i].ratio2}',
                                                    style:
                                                        AppTextStyle.head4TextStyle(
                                                            context),
                                                  )),
                                              const SizedBox(
                                                height: 6.0,
                                              ),
                                              Text(
                                                logic.match.options?[i]
                                                        .optionName ??
                                                    '',
                                                style: AppTextStyle.head6TextStyle(
                                                    context),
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
                          style: AppTextStyle.head5TextStyle(context),
                        ),
                      ),
                      Obx(() {
                        return Container(
                          padding: const EdgeInsets.all(10.0),
                          margin: const EdgeInsets.all(20.0),
                          decoration: BoxDecoration(
                            // borderRadius: BorderRadius.circular(10.0),
                            color: Theme.of(context).cardColor,
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    logic.match.event?.name ?? '',
                                    style: AppTextStyle.head2TextStyle(context),
                                  ),
                                  Icon(
                                    Icons.close,
                                    color: Theme.of(context).primaryColor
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
                                    style: AppTextStyle.head2TextStyle(context),
                                  ),
                                  Text(
                                    logic.selectedOptions.value,
                                    style: AppTextStyle.head2TextStyle(context),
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
                                    style: AppTextStyle.head2TextStyle(context),
                                  ),
                                  Text(
                                    '1 x ${logic.ratio.value}',
                                    style: AppTextStyle.head2TextStyle(context),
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
                              style: AppTextStyle.head2TextStyle(context),
                            ),
                          ),
                        );
                      }),
                      Padding(
                        padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                        child: WinText(amount: logic.investAmountController, ratio: logic.ratio),
                      ),


                      Center(
                        child: CustomElevatedButton(
                          text:' Predict Now',
                          onPressed: () async {
                            if (logic.profile.user!.balance!.toDouble() <
                                logic.investAmountController.text.toDouble()) {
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
                          },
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
