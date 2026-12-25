import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_buttons.dart';

import '../../constants/app_text_styles.dart';
import 'bottom_bar/bottom_bar_view.dart';

class TicketSuccess extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Icon(
          Icons.verified,
          color: Colors.greenAccent,
          size: 80,
        ),
        SizedBox(height: 10),
        Text(
          "Ticket Reservation Completed",
          textAlign: TextAlign.center,
          style: AppTextStyle.head10TextStyle(context),
        ),
        SizedBox(height: 10),
        Text(
          "Please buy your ticket_confirm and make the payment at least 30 minutes before the session time. You can check your ticket_confirm from the My Tickets tab.",
          textAlign: TextAlign.center,
          style: AppTextStyle.head7TextStyle(context),
        ),
        SizedBox(height: 50),
        SuperButton(
                      title: 'Home', 
                       onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: ((context) => TicketBottomBar())),
                (_) => false);
          },
                      ), 
      ],
    );
  }
}
