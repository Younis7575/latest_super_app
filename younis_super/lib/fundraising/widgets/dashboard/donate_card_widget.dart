// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/donate_card.dart';
import 'package:get/get.dart';
import 'package:fuodz/fundraising/utils/dimensions.dart';
import '../../utils/strings.dart';
import '../buttons/primary_button_widget.dart';
import 'donate_widgets.dart';

class DonateCardWidget extends StatelessWidget {
  final String img, tag, title, subTitle;
  final double goal, raised;
  final Widget? widget;
  final VoidCallback? onTap;
  final VoidCallback onPressed;
  DonateCardWidget({
    Key? key,
    this.widget,
    required this.img,
    required this.tag,
    required this.title,
    required this.subTitle,
    required this.goal,
    required this.raised,
    this.onTap,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: CutCard(
          painter: CustomDonateCard(), 
          child: Padding(
            padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 36),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: CachedNetworkImage(
                    imageUrl: img,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
                Container( 
                  margin: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      titleAndSubtitleWidget(
                        context,
                        title: title,
                        subTitle: subTitle,
                      ),
                      SizedBox(height: 20,),
                      ourGoalWidget(
                        context,
                        goal,
                        raised,
                      ), 
                      Padding(
                        padding: EdgeInsets.only(
                            top: Dimensions.defaultPaddingSize * 0.5),
                        child: PrimaryButtonWidget(
                          text: Strings.donateNow.tr,
                          onPressed: onPressed,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
