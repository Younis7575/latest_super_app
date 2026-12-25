import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_images.dart';
import 'package:fuodz/zocdoc/en.dart'; 
import 'package:fuodz/zocdoc/views/HomeScreen.dart';
import 'package:fuodz/zocdoc/views/SpecialityScreen.dart';
import 'package:fuodz/zocdoc/views/UserPastAppointments.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';


class TabsScreen extends StatefulWidget {
  @override
  _TabsScreenState createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> {
  List<Widget> screens = [
    HomeScreen(),
    UserPastAppointments(),
    SpecialityScreen(),
    // ChatListScreen(),
  ];

  int index = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      body: screens[index],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color:  PaintColor.appBarColor,
        ),
        child: BottomNavigationBar(
          backgroundColor:   PaintColor.appBarColor,
          items: [
            BottomNavigationBarItem(
              icon: Image.asset(gifpath.home2, height: 30, width: 25,color: PaintColor.iconColor2,),
              label: HOME,
            ),
            BottomNavigationBarItem(
              icon: 
              Image.asset(
                index == 1
                    ? AppImages.activAppointment
                    : gifpath.appoint,
                //"assets/images/appointment_unactive.png",
                height: 25,
                width: 25,
                fit: BoxFit.cover,
                color: PaintColor.iconColor2
              ),
              label: APPOINTMENT,
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                gifpath.specialist,
                // index == 2
                //     ? "assets/images/d_l_active.png"
                //     : "assets/images/d_l_unactive.png",
                height: 25,
                width: 25,
                fit: BoxFit.cover,
                color: PaintColor.iconColor2
              ),
              label: SPECIALIST,
            ),
            // BottomNavigationBarItem(
            //   icon: Image.asset(gifpath.chat2, height: 30, width: 25,),
            //   label: RECENT_CHATS,
            // ),
          ],
          selectedLabelStyle: GoogleFonts.poppins(
            color: AppColor.primaryColor,
            fontSize: 8,
          ),
          type: BottomNavigationBarType.fixed,
          unselectedLabelStyle: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 7,
          ),
          unselectedItemColor: PaintColor.unselectedAppbarTextColor,
          selectedItemColor:PaintColor.selectedAppbarTextColor,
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
}
