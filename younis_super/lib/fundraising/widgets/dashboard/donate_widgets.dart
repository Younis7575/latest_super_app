import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:google_fonts/google_fonts.dart'; 
import 'package:fuodz/fundraising/utils/custom_color.dart';
import 'package:fuodz/fundraising/utils/dimensions.dart';
import '../../utils/custom_style.dart';
import '../../utils/size.dart';
import '../../utils/strings.dart';

// Widget topImageWidget(BuildContext context, img, tag) {
//   return Stack(
//     children: [
//       Container(
//         height: Dimensions.heightSize * 16,
//         decoration: BoxDecoration(
//           image: DecorationImage(
//             image: NetworkImage(img),
//             fit: BoxFit.cover,
//           ),
//           // borderRadius: BorderRadius.circular(Dimensions.radius * 1.5),
//         ),
//       ),
//       Image.asset(Assets.effectsShape),
//       Positioned(
//         top: 14,
//         left: 13,
//         child: Text(
//           '#$tag',
//           style: GoogleFonts.nunito(
//             fontSize: Dimensions.extraSmallTextSize,
//             color: CustomColor.whiteColor,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       )
//     ],
//   );
// }

Widget titleAndSubtitleWidget(BuildContext context,
    {title, subTitle, bool? subtile = true}) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center, 
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(title, 
      // style: CustomStyle.defaultTitleStyle
      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
      ),
      addVerticalSpace(subtile == true ? Dimensions.heightSize * 0.5 : 0),
      subtile == true
          ? Html(
              data: subTitle,
            )
          :  Text('')
    ],
  );
}

Widget progressIndicator(BuildContext context, var amount) {
  final mainValue = amount > 100 ? 100 : amount;
  final percent = mainValue.toInt();
  return Padding(
    padding:
        EdgeInsets.symmetric(vertical: Dimensions.defaultPaddingSize * 0.3),
    child: Stack(
      alignment: Alignment.centerLeft,
      clipBehavior: Clip.none,
      children: <Widget>[
        Padding(
          padding:  EdgeInsets.all(5),
          child: Container(
            width: 300,
            height: 3,
            decoration: BoxDecoration(
              color: CustomColor.secondaryColor.withOpacity(0.50),
              borderRadius: BorderRadius.circular(100),
            ),
          ),
        ),
        Container(
          width: (300 * mainValue) / 100,
          height: 4,
          decoration:  BoxDecoration(
            color: SuperLook.green,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(100),
              bottomLeft: Radius.circular(100),
            ),
          ),
        ),
        Positioned(
          left: (285 * mainValue) / 100,
          child:  CircleAvatar(
            radius: 8,
            backgroundColor: SuperLook.green,
            child: CircleAvatar(
              radius: 4,
              backgroundColor: CustomColor.whiteColor,
            ),
          ),
        ),
        Positioned(
          left: (280 * mainValue) / 100,
          bottom: 20,
          child: Column(
            children: [
              Text(
                '${percent.toString()}%',
               style: TextStyle(color: Theme.of(context).textTheme. bodySmall!.color),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget ourGoalWidget(
  BuildContext context,
  goal,
  raised,
) {
  return Padding(
    padding: EdgeInsets.only(top: Dimensions.defaultPaddingSize * 0.4),
    child: Column(
      children: [
        progressIndicator(context, (100 / goal) * raised),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            _labelWidget(Strings.ourGoal, goal.toString()),
            _labelWidget(Strings.raised, raised.toString()),
            _labelWidget(Strings.toGo, (goal - raised).toString()),
          ],
        ),
      ],
    ),
  );
}

_labelWidget(String title, String amount) {
  return Column(
    crossAxisAlignment: crossStart,
    children: [
      Text(
        title,
        style: CustomStyle.defaultSubTitleStyle.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      Text(
        '\$$amount',
        style: GoogleFonts.nunito(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: AppColor.shimmerBaseColor,
        ),
      ),
    ],
  );
}

class SliderCustomTrackShape extends RoundedRectSliderTrackShape {
  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double? trackHeight = sliderTheme.trackHeight;
    final double trackLeft = offset.dx;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight!) / 2;
    final double trackWidth = parentBox.size.width;
    return Rect.fromLTWH(
      trackLeft,
      trackTop,
      trackWidth,
      trackHeight,
    );
  }
}
