import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/custom_color.dart';
import '../../utils/dimensions.dart';
import '../../utils/size.dart';

class TransactionWidget extends StatelessWidget {
  const TransactionWidget(
      {super.key,
      required this.amount,
      required this.title,
      required this.dateText,
      required this.transaction,
      required this.monthText});
  final String title, monthText, dateText, amount, transaction;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.defaultPaddingSize * 0.3),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radius),
          color: CustomColor.primaryColor.withOpacity(0.05),
        ),
        padding: EdgeInsets.only(right: Dimensions.defaultPaddingSize * 0.2),
        height: Dimensions.heightSize * 6,
        child: Row(
          children: [

            Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: mainCenter,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: crossCenter,
                  children: [
                    Text(
                      dateText,
                      style: GoogleFonts.inter(
                        fontSize: Dimensions.smallTextSize * 1.5,
                        fontWeight: FontWeight.w800,
                        color: CustomColor.primaryColor,
                      ),
                    ),
                    Text(
                      monthText.toUpperCase(),
                      style: GoogleFonts.inter(
                        fontSize: Dimensions.smallTextSize - 1,
                        fontWeight: FontWeight.w500,
                        color: CustomColor.primaryColor,
                      ),
                    ),
                  ],
                )),
            Container(
              height: Dimensions.heightSize * 3,
              width: Dimensions.widthSize * 0.2,
              color: SuperLook.raised,
            ),
            addHorizontalSpace(Dimensions.widthSize),
            Expanded(
              flex: 8,
              child: Column(
                crossAxisAlignment: crossStart,
                mainAxisAlignment: mainCenter,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: Dimensions.defaultTextSize,
                      fontWeight: FontWeight.w700,
                      color: CustomColor.primaryColor,
                    ),
                  ),
                  addVerticalSpace(Dimensions.widthSize * 0.7),
                  Text(
                    transaction,
                    style: GoogleFonts.inter(
                      fontSize: Dimensions.smallTextSize - 2,
                      fontWeight: FontWeight.w500,
                      color: CustomColor.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                amount,
                style: GoogleFonts.inter(
                  fontSize: Dimensions.defaultTextSize-2,
                  fontWeight: FontWeight.w700,
                  color: CustomColor.primaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
