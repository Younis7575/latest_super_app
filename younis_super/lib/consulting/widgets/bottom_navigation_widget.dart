import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/social/util/shared_prefs.dart'; 
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/lawyer/controllers/all_blogs_controller.dart';
import 'package:fuodz/consulting/user/screens/appointment_history_screen.dart';
import 'package:fuodz/consulting/lawyer/screens/blogs_screen.dart';
import 'package:fuodz/consulting/user/controllers/all_law_firms_controller.dart';
import 'package:fuodz/consulting/user/controllers/customer_appointment_history_controller.dart';
import 'package:fuodz/consulting/user/screens/category_screen.dart';
import 'package:fuodz/consulting/user/screens/law_firms_screen.dart';
import 'package:fuodz/consulting/user/screens/lawyers_screen.dart';
import 'package:fuodz/services/auth.service.dart'; 
import 'package:get/get.dart';
import '../user/screens/con_home_screen.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';

class ConsultingBottomNavigationWidget extends StatefulWidget {
  @override
  State<ConsultingBottomNavigationWidget> createState() =>
      _ConsultingBottomNavigationWidgetState();
} 

class _ConsultingBottomNavigationWidgetState
    extends State<ConsultingBottomNavigationWidget> {
  int index = 0;
  @override
  void initState() {
    getData();
    super.initState();
  }

  String appName = '';
  getData() async {
    var name = await SharedPrefs().getAppName();
    setState(() {
      appName = name;
    });
  }

  final List<Widget> screens = [
    LawyersScreen(),
    ConsultingHomeScreen(),
    CategoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
       backgroundColor: PaintColor.bgColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.zero,
          ),
        ),
        child: ListView(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: PaintColor.appBarColor,
              ), //BoxDecoration
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [],
              ),
            ), //DrawerHeader

            Container(
              decoration: BoxDecoration( 
                borderRadius: BorderRadius.only(
                  topRight: Radius.zero,
                ),
              ),
              child: Column(
                children: [
                  ListTile(
                    isThreeLine: false,
                    dense: true,
                    visualDensity:
                        const VisualDensity(vertical: -1, horizontal: -3),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    leading: Icon(Icons.folder,color: PaintColor.iconColor2,),
                    title: Text(
                      'Appointment History',
                      style: AppTextStyle.head7TextStyle(context),
                    ),
                    onTap: AuthServices.authenticated()
                        ? () {
                            // Get.toNamed(PageRoutes.appointmentHistoryScreen);
                            Get.put(
                                () => CustomerAppointmentHistoryController());
                            Get.to(() => AppointmentHistoryScreen());
                          }
                        : () {},
                  ),
                  ListTile(
                    isThreeLine: false,
                    dense: true,
                    visualDensity:
                        const VisualDensity(vertical: -1, horizontal: -3),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    leading:Icon(Icons.adobe_rounded,color: PaintColor.iconColor2,),
                    title: Text(
                      'Law Firms',
                      style: AppTextStyle.head7TextStyle(context),
                    ),
                    onTap: () {
                      Get.put(() => AllLawFirmsController());
                      Get.to(() => LawFirmsScreen());
                    },
                  ),
                  ListTile(
                    isThreeLine: false,
                    dense: true,
                    visualDensity:
                        const VisualDensity(vertical: -1, horizontal: -3),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    leading: Icon(Icons.article_outlined,color: PaintColor.iconColor2,),
                    title: Text(
                      'Blogs',
                      style: AppTextStyle.head7TextStyle(context),
                    ),
                    // ),
                    // onTap: () {
                    // },
                    onTap: () {
                      Get.put(() => AllBlogsController());
                      Get.to(() => const BlogsScreen());
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          index == 1
              ? appName
              : index == 0
                  ? 'Professional Lawyers'
                  : index == 2
                      ? 'Categories'
                      : '',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium!.color,
          ),
        ),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        // The menu takes the place of the back arrow, so the way out is here.
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      body: screens[index],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: PaintColor.appBarColor,
        items: [
          BottomNavigationBarItem(
            backgroundColor: PaintColor.appBarColor,
              icon: Icon(Icons.person),
              label: 'Lawyers'),
          BottomNavigationBarItem(
            backgroundColor: PaintColor.appBarColor,
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            backgroundColor: PaintColor.appBarColor,
              icon: Icon(Icons.category),
              label: 'Category'),
        ],
        currentIndex: index,
        selectedItemColor: PaintColor.selectedAppbarTextColor,
        unselectedItemColor: PaintColor.unselectedAppbarTextColor,
        onTap: (i) {
          setState(() {
            index = i;
          });
        },
      ),
    );
  }
}
