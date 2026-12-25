import 'package:fuodz/fundraising/utils/dimensions.dart';
import 'package:flutter/material.dart';

import '../../utils/custom_color.dart';
import '../../utils/custom_style.dart';
import '../../utils/size.dart';

class PreviewChargeWidget extends StatelessWidget {
  PreviewChargeWidget({super.key, required this.title, required this.value});
  final String title, value;
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: Dimensions.defaultPaddingSize * 0.5),
            child: Row(
              mainAxisAlignment: mainSpaceBet,
              children: [
                Text(
                  title,
                  style: CustomStyle.previewTitle,
                ),
                Text(
                  value,
                  style: CustomStyle.previewValue,
                ),
              ],
            ),
          ),
          addVerticalSpace(Dimensions.heightSize),
          Divider(
            color: CustomColor.primaryTextColor.withOpacity(0.1),
            thickness: 1,
          ),
          addVerticalSpace(Dimensions.heightSize),
        ],
      ),
    );
  }
}
