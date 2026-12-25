import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:date_time_format/date_time_format.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_category_card.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';

import '../../constants/app_text_styles.dart';
import '../app/data/models/response/bet_log_model.dart';


class MyBetWidget extends StatelessWidget {
  const MyBetWidget(
      {Key? key,
      required this.betLogModel,
      required this.index,
      required this.visible})
      : super(key: key);
  final BetLogModel betLogModel;
  final int index;
  final String visible;

  String betStatus(int status) {
    switch (status) {
      case 0:
        return "Pending";
      case 1:
        return "Won";
      case 2:
        return "Refunded";
      case -1:
        return "Lost";
      default:
        return "Pending";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: visible == betLogModel.logs![index].status! || visible == "3",
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CutCard(
          painter: CustomLawyerCard(),
          // padding: const EdgeInsets.all(10.0),
          // margin: const EdgeInsets.all(10.0),
          // decoration: BoxDecoration(
          //   // borderRadius: BorderRadius.circular(10.0),
          //   color: Theme.of(context).cardColor,
          // ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      betLogModel.logs![index].betoption!.optionName!,
                      style: AppTextStyle.head1TextStyle(context),
                    ),
                    Text(
                      DateTimeFormat.format(
                          DateTime.parse(betLogModel.logs![index].createdAt!),
                          format: DateTimeFormats.american),
                      style: AppTextStyle.head2TextStyle(context),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 4.0,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Match Result:',
                      style: AppTextStyle.head3TextStyle(context),
                    ),
                    Text(
                      betStatus(int.parse(betLogModel.logs![index].status!)),
                      style: AppTextStyle.head6TextStyle(context),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 4.0,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${betLogModel.logs?[index].match?.team1 ?? ''} - ${betLogModel.logs?[index].match?.team2 ?? ''}: (Odds)',
                      style: AppTextStyle.head2TextStyle(context),
                    ),
                    Text(
                      betLogModel.logs![index].ratio!,
                      style: AppTextStyle.head4TextStyle(context),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 4.0,
                ),
                const Divider(),
                const SizedBox(
                  height: 4.0,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        Text(
                          'Stake',
                          style: AppTextStyle.head2TextStyle(context),
                        ),
                        const SizedBox(
                          height: 4.0,
                        ),
                        Text(
                          '\$${betLogModel.logs?[index].investAmount}',
                          style: AppTextStyle.head2TextStyle(context),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          'Return',
                          style: AppTextStyle.head3TextStyle(context),
                        ),
                        const SizedBox(
                          height: 4.0,
                        ),
                        Text(
                          '\$${betLogModel.logs?[index].returnAmount}',
                          style: AppTextStyle.head3TextStyle(context),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          'Result',
                          style: AppTextStyle.head1TextStyle(context),
                        ),
                        const SizedBox(
                          height: 4.0,
                        ),
                        Text(
                          betStatus(int.parse(betLogModel.logs![index].status!)),
                          style: AppTextStyle.head1TextStyle(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
