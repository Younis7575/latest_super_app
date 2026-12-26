import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/custom_color.dart';
import '../../utils/custom_style.dart';
import '../../utils/dimensions.dart';
import '../../utils/size.dart';
import '../../widgets/others/custom_clip_path.dart';

class EventDetailsWidget extends StatelessWidget {
  final String img, tag, title, details, date, year;

  const EventDetailsWidget({
    Key? key,
    required this.img,
    required this.tag,
    required this.title,
    required this.details,
    required this.date,
    required this.year,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: MediaQuery.of(context).size.height * 0.2,
          margin: EdgeInsets.all(Dimensions.marginSize * 0.4),
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(img),
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(Dimensions.radius * 2),
              topRight: Radius.circular(Dimensions.radius * 2),
              bottomLeft: Radius.circular(Dimensions.radius * 3),
              bottomRight: Radius.circular(Dimensions.radius * 3),
            ),
          ),
        ),
        Positioned(
          top: 90,
          child: Container(
            height: MediaQuery.of(context).size.height * 1.52,
            width: MediaQuery.of(context).size.width * 0.87,
            padding: EdgeInsets.all(Dimensions.defaultPaddingSize * 0.7),
            margin: EdgeInsets.symmetric(horizontal: Dimensions.marginSize),
            decoration: BoxDecoration(
              color: CustomColor.whiteColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Dimensions.radius * 1.5),
                topRight: Radius.circular(Dimensions.radius * 1.5),
                bottomLeft: Radius.circular(Dimensions.radius * 1.5),
                bottomRight: Radius.circular(Dimensions.radius * 1.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: crossStart,
              mainAxisSize: mainMin,
              children: [
                _textWidget(context),
              ],
            ),
          ),
        ),
        Positioned(
          top: 60,
          right: 65,
          child: ClipPath(
            clipper: CustomClipPath(),
            child: Container(
                height: Dimensions.heightSize * 4.4,
                alignment: Alignment.center,
                width: Dimensions.widthSize * 9,
                padding: EdgeInsets.only(
                  top: Dimensions.defaultPaddingSize * 0.2,
                  left: Dimensions.defaultPaddingSize * 0.2,
                  right: Dimensions.defaultPaddingSize * 0.2,
                ),
                decoration: BoxDecoration(
                  color: SuperLook.raised,
                  borderRadius: BorderRadius.only(),
                ),
                child: Column(
                  crossAxisAlignment: crossStart,
                  mainAxisAlignment: mainCenter,
                  children: [
                    Text(
                      date,
                      style: GoogleFonts.nunito(
                        color: CustomColor.whiteColor,
                        fontSize: Dimensions.mediumTextSize,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      year,
                      style: GoogleFonts.nunito(
                        color: CustomColor.whiteColor,
                        fontSize: Dimensions.smallestTextSize * 0.85,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                )),
          ),
        )
      ],
    );
  }

  _textWidget(BuildContext context) {
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        Text(
          tag,
          style: GoogleFonts.nunito(
            color: CustomColor.primaryColor,
            fontSize: Dimensions.extraSmallTextSize,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          title,
          style: CustomStyle.f18w700priText,
        ),
        addVerticalSpace(Dimensions.heightSize * 0.6),
        Html(data: details)
      ],
    );
  }
}
