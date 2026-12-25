import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 

import 'package:get/get.dart';

import '../../config/app_colors.dart'; 

import '../../widgets/appbar_widget.dart';
import '../../widgets/button_widget.dart';

class LawyerContactUsScreen extends StatelessWidget {
  const LawyerContactUsScreen ({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold( 
       backgroundColor: PaintColor.bgColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBarWidget(
          leadingIcon: Icons.arrow_left,
          leadingOnTap: () {
            Get.back();
          },
          richTextSpan:   TextSpan(
            text: 'Contact Us',
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,fontSize: 16),
            children: <TextSpan>[],
          ),
        ),
      ),
      body:  
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Image.asset("assets/images/contactus-banner.png"),
                  ),
                  const SizedBox(height: 18),
                    Text(
                    "Submit your Querries",
                    style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                  ),
                  const SizedBox(height: 18),
              
                  const SizedBox(height: 14),
                  CutCard(
                    painter: RectangleCard(),
                    child: TextField(
                      style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                      maxLines: 5,
                      // controller: controller,
                      decoration: InputDecoration(
                        hintText: "Message Here",
                        hintStyle:    TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                        labelStyle:   TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                        contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                        isDense: true,
                        border: InputBorder.none,
             
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  ButtonWidgetOne(
                      onTap: () {},
                      buttonText: "Submit",
                      buttonTextStyle:   TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                      borderRadius: 10,
                      buttonColor: AppColors.primaryColor),
                ],
              ),
            ),
          ),
       
    );
  }
}
