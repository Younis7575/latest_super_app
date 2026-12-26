import 'dart:io';

import 'package:fuodz/client/views/pages/profile/gifpath.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/views/ChatListScreen.dart';
import 'package:fuodz/zocdoc/views/Doctor/DoctorDashboard.dart';
import 'package:fuodz/zocdoc/views/Doctor/DoctorPastAppointments.dart';
import 'package:fuodz/zocdoc/views/Doctor/DoctorProfile.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'moreScreen/more_info_screen.dart';

class DoctorTabsScreen extends StatefulWidget {
  @override
  _DoctorTabsScreenState createState() => _DoctorTabsScreenState();
}

class _DoctorTabsScreenState extends State<DoctorTabsScreen> {
  List<Widget> screens = [
    DoctorDashboard(),
    DoctorPastAppointments(),
    DoctorProfile(),
    // ChatListScreen(),
    MoreInfoScreen(),
    // LogOutScreen(),
  ];

  int index = 0;
  FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;

  Future<bool> willPopScope() async {
    exit(0);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: willPopScope,
      child: Scaffold(
        backgroundColor: PaintColor.appBarColor,
        body: screens[index],
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: PaintColor.appBarColor,
          items: [
            BottomNavigationBarItem(
              backgroundColor: PaintColor.appBarColor,
              icon: Image.asset(
                gifpath.home1,
                height: 30,
                width: 25,
                color: index == 0 ? Colors.white : Colors.grey,
              ),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                gifpath.appoint,
                height: 30,
                width: 25,
                color: index == 1 ? Colors.white : Colors.grey,
              ),
              label: "Appointment",
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                gifpath.edit,
                height: 30,
                width: 25,
                color: index == 2 ? Colors.white : Colors.grey,
              ),
              label: "Edit profile",
            ),
            // BottomNavigationBarItem(
            //   icon: Image.asset(
            //     gifpath.chat2,
            //     height: 30,
            //     width: 25,
            //   ),
            //   label: RECENT_CHATS,
            // ),
            BottomNavigationBarItem(
              icon: Image.asset(
                gifpath.more,
                height: 30,
                width: 25,
                color: index == 3 ? Colors.white : Colors.grey,
              ),
              label: "More",
            ),
          ],
          selectedLabelStyle: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 11,
          ),
          type: BottomNavigationBarType.fixed,
          unselectedLabelStyle: GoogleFonts.poppins(
            color: Colors.grey,
            fontSize: 11,
          ),
          unselectedItemColor: Colors.grey,
          selectedItemColor: Colors.white,
          onTap: (i) {
            setState(() {
              index = i;
            });
          },
          currentIndex: index,
        ),
      ),
    );
  }

  messageDialog(String s1, String s2) {
    return showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            title: Text(
              s1,
              style: GoogleFonts.comfortaa(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyMedium!.color,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s2,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                  ),
                )
              ],
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await SharedPreferences.getInstance().then((pref) {
                    pref.setBool("isLoggedInAsDoctor", false);
                  });
                },
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                ),
                child: Text(
                  YES,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    color: BLACK,
                  ),
                ),
              ),
            ],
          );
        });
  }
}
