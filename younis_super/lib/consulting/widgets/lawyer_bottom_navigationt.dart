import 'package:cool_alert/cool_alert.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import 'package:fuodz/client/requests/auth.request.dart';
import 'package:fuodz/client/views/pages/splash.page.dart';
import 'package:fuodz/client/views/pages/wallet/wallet.page.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/api_services/get_service.dart';
import 'package:fuodz/consulting/api_services/urls.dart';
import 'package:fuodz/consulting/config/app_colors.dart';
import 'package:fuodz/consulting/lawyer/controllers/all_blogs_controller.dart';
import 'package:fuodz/consulting/lawyer/controllers/appoinment_schedules_controller.dart';
import 'package:fuodz/consulting/lawyer/controllers/content_pages_controller.dart';
import 'package:fuodz/consulting/lawyer/controllers/lawyer_appointment_history_controller.dart';
import 'package:fuodz/consulting/lawyer/repositories/lawyer_appointment_history_repo.dart';
import 'package:fuodz/consulting/lawyer/routes.dart';
import 'package:fuodz/consulting/lawyer/screens/appointment_history_screen.dart';
import 'package:fuodz/consulting/lawyer/screens/blogs_screen.dart';
import 'package:fuodz/consulting/lawyer/screens/contact_us_screen.dart';
import 'package:fuodz/consulting/lawyer/screens/home_screen.dart';
import 'package:fuodz/consulting/lawyer/screens/lawyer_profile_screen.dart';
import 'package:fuodz/consulting/lawyer/screens/privacy_policy_screen.dart';
import 'package:fuodz/consulting/lawyer/screens/schedule_app_slots_screen.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:get/get.dart'; 
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';

import 'appbar_widget.dart';

class LawyerBottomNavigationWidget extends StatefulWidget {
  const LawyerBottomNavigationWidget({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _LawyerBottomNavigationWidgetState createState() =>
      _LawyerBottomNavigationWidgetState();
}

class _LawyerBottomNavigationWidgetState
    extends State<LawyerBottomNavigationWidget> {
  var scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 1;

  @override
  void initState() {
    Get.put(GeneralController());
    Get.put(LawyerAppointmentHistoryController());
    // if (Get.find<GeneralController>().storageBox.hasData('userData')) {
    //   Get.find<GeneralController>().currentLawyerModel =
    //       GetLoggedInLawyerDataModel.fromJson(jsonDecode(
    //           Get.find<GeneralController>().storageBox.read('userData')));
    getMethod(context, "$getLawyerAppointmentHistory?page=1", null, true,
        getAllLawyerAppointmentHistoryRepo);
    // }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> widgetScreens = <Widget>[
      AppointmentHistoryScreen(),
      LawyerSideHomeScreen(userWaitingOnTap: () {
        setState(() => _currentIndex = 0);
      }),
      WalletPage()
    ];
    return ModalProgressHUD(
        progressIndicator: CircularProgressIndicator(
            // color: PaintColor.PaintNeon,
            ),
        inAsyncCall: Get.find<GeneralController>().formLoaderController,
        child: Scaffold(
          backgroundColor: PaintColor.bgColor,
          key: scaffoldKey,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: AppBarWidget(
              richTextSpan: TextSpan(
                text: _currentIndex == 1
                    ? 'Law '
                    : _currentIndex == 0
                        ? 'Appointment History'
                        : _currentIndex == 2
                            ? 'Wallet'
                            : '',
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium!.color),
                children: <TextSpan>[
                  _currentIndex == 1
                      ? TextSpan(
                          text: 'Advisor',
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .color),
                        )
                      : const TextSpan(),
                ],
              ),
              leadingIcon: Icons.arrow_left,
              leadingOnTap: () {
                scaffoldKey.currentState?.openDrawer();
              },
            ),
          ),
          body: Center(
            child: widgetScreens.elementAt(_currentIndex),
          ),
          drawer: Drawer(
            backgroundColor: PaintColor.bgColor,
            shape:
                const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            child: ListView(
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(
                    color:  PaintColor.bgColor,
                  ), //BoxDecoration
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.fromLTRB(0, 0, 16, 0),
                        decoration: const BoxDecoration(shape: BoxShape.circle),
                        child: AuthServices.authenticated()
                            ? AuthServices.currentUser!.photo != ''
                                ? CircleAvatar(
                                    backgroundImage: const AssetImage(
                                      "assets/icons/user-avatar.png",
                                    ),
                                    foregroundImage: NetworkImage(
                                        mediaLink(AuthServices.currentUser!.photo)),
                                    radius: 35.h,
                                    backgroundColor: AppColors.transparent,
                                    foregroundColor: AppColors.transparent,
                                  )
                                : Image.asset(
                                    "assets/icons/user-avatar.png",
                                    height: 60.h,
                                  )
                            : Image.asset(
                                "assets/icons/user-avatar.png",
                                height: 60.h,
                                fit: BoxFit.contain,
                              ),
                      ),
                      Flexible(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AuthServices.authenticated()
                                ? Text(
                                    "${AuthServices.currentUser!.name} ",
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .color),
                                  )
                                : GestureDetector(
                                    onTap: () {
                                      Get.toNamed(PageRoutes.signinScreen);
                                    },
                                    child: Text(
                                      "Sign In",
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .color),
                                    ),
                                  ),
                            SizedBox(
                              height: 2.h,
                            ),
                            Text(
                              AuthServices.authenticated()
                                  // ? "${loggedInUserLogic.loggedInUserModel.data!.email}"
                                  ? "${AuthServices.currentUser!.email} "
                                  : "",
                              style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ), //DrawerHeader
                Container(
                  decoration:
                      const BoxDecoration(borderRadius: BorderRadius.zero),
                  child: Column(
                    children: [
                      ListTile(
                        isThreeLine: false,
                        dense: true,
                        visualDensity:
                            const VisualDensity(vertical: -1, horizontal: -3),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 0),
                        leading: Icon(Icons.timer ,color: PaintColor.iconColor2,),
                        title: Text(
                          'Schedule App Slots',
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .color),
                        ),
                        onTap: AuthServices.authenticated()
                            ? () {
                                // Get.toNamed(PageRoutes.scheduleAppSlots);
                                Get.put(
                                    () => GetAppoinmentSchedulesController());
                                Get.to(() => ScheduleAppSlotsScreen());
                              }
                            : () {},
                      ),
                      AuthServices.authenticated()
                          ? ListTile(
                              isThreeLine: false,
                              dense: true,
                              visualDensity: const VisualDensity(
                                  vertical: -3, horizontal: -3),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 0),
                              leading: Icon(Icons.people_alt,color: PaintColor.iconColor2),
                              title: Text(
                                'Profile',
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .color),
                              ),
                              onTap: () {
                                //  Get.put(()=>EditProfileController());
                                Get.to(() => LawyerProfileScreen());
                                // Get.toNamed(PageRoutes.lawyerProfileScreen);
                              },
                            )
                          : const SizedBox(),

                      ListTile(
                          isThreeLine: false,
                          dense: true,
                          visualDensity:
                              const VisualDensity(vertical: -1, horizontal: -3),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 0),
                          leading: Icon(Icons.folder,color: PaintColor.iconColor2),
                          title: Text(
                            'Appointment History',
                            style: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .color),
                          ),
                          onTap: AuthServices.authenticated()
                              ? () {
                                  // The history itself, not the schedule.
                                  setState(() => _currentIndex = 0);
                                  scaffoldKey.currentState?.closeDrawer();
                                }
                              : () {
                                  // Get.find<GeneralController>()
                                  //     .showMessageDialog(context);
                                }),
                      ListTile(
                        isThreeLine: false,
                        dense: true,
                        visualDensity:
                            const VisualDensity(vertical: -1, horizontal: -3),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 0),
                        leading: Icon(Icons.article_outlined,color: PaintColor.iconColor2),
                        title: Text(
                          'Blogs',
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .color
                                  ),
                        ),
                        onTap: () {
                          // Get.toNamed(PageRoutes.blogsScreen);
                          Get.put(() => AllBlogsController());
                          Get.to(() => BlogsScreen());
                        },
                      ),
                      ListTile(
                        isThreeLine: false,
                        dense: true,
                        visualDensity:
                            const VisualDensity(vertical: -1, horizontal: -3),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 0),
                        leading: Icon(Icons.group,color: PaintColor.iconColor2),
                        title: Text(
                          'About Us',
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .color),
                        ),
                        onTap: () {
                          Get.to(() => LawyerPrivacyPolicyScreen(
                              page: 'about', title: 'About Us'));
                        },
                      ),
                      ListTile(
                        isThreeLine: false,
                        dense: true,
                        visualDensity:
                            const VisualDensity(vertical: -1, horizontal: -3),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 0),
                        leading: Icon(Icons.message_outlined,color: PaintColor.iconColor2),
                        title: Text(
                          'Contact Us',
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .color),
                        ),
                        onTap: () {
                          // Get.toNamed(PageRoutes.contactusScreen);
                          Get.to(() => LawyerContactUsScreen());
                        },
                      ),
                      ListTile(
                        isThreeLine: false,
                        dense: true,
                        visualDensity:
                            const VisualDensity(vertical: -1, horizontal: -3),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 0),
                        leading: ImageIcon(
                          AssetImage("assets/icons/Chield_alt.png"),
                          color: Theme.of(context).primaryColor,
                        ),
                        title: Text(
                          'Privacy Policy',
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .color),
                        ),
                        onTap: () {
                          // Get.toNamed(PageRoutes.privacyPolicyScreen);

                          Get.put(() => GetContentPagesController());
                          Get.to(() => LawyerPrivacyPolicyScreen());
                        },
                      ),

                      ListTile(
                        isThreeLine: false,
                        dense: true,
                        visualDensity:
                            const VisualDensity(vertical: -1, horizontal: -3),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 0),
                        leading: Icon(Icons.logout,color: PaintColor.iconColor2),
                        title: Text(
                          'Logout',
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .color),
                        ),
                        onTap: () {
                          logoutPressed();
                        },
                      )
                      //     : const SizedBox(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BottomNavigationBar(
            backgroundColor: PaintColor.appBarColor,
            
            items: [
              BottomNavigationBarItem(
                icon: Image.asset(
                  gifpath.history,
                  height: 30,
                  width: 25,
                  color: _currentIndex == 0 ? Colors.white : Colors.grey,
                ),
                label: 'Appointments',
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  gifpath.home2,
                  height: 30,
                  width: 25,
                  color: _currentIndex == 1 ? Colors.white : Colors.grey,
                ),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  gifpath.wallet,
                  height: 30,
                  width: 25,
                  color: _currentIndex == 2 ? Colors.white : Colors.grey,
                ),
                label: 'Wallet',
              ),
            ],
            currentIndex: _currentIndex,
            selectedItemColor: PaintColor.selectedAppbarTextColor,
            unselectedItemColor: PaintColor.unselectedAppbarTextColor,
            selectedLabelStyle: TextStyle(color: AppColor.primaryColor),
            onTap: (i) {
              setState(() {
                _currentIndex = i;
              });
            },
          ),
        ));
    // });
  }

  logoutPressed() async {
    CoolAlert.show(
      borderRadius: 0.0,
      context: context,
      type: CoolAlertType.confirm,
      title: "Logout".tr,
      text: "Are you sure you want to logout?".tr,
      onConfirmBtnTap: () {
        Get.back();
        processLogout();
      },
    );
  }

  void processLogout() async {
    //
    CoolAlert.show(
      borderRadius: 0.0,
      context: context,
      type: CoolAlertType.loading,
      title: "Logout".tr,
      text: "Logging out Please wait...".tr,
      barrierDismissible: false,
    );

    //
    final apiResponse = await AuthRequest().logoutRequest();

    //
    Get.back();

    if (!apiResponse.allGood) {
      //
      CoolAlert.show(
        borderRadius: 0.0,
        context: context,
        type: CoolAlertType.error,
        title: "Logout",
        text: apiResponse.message,
      );
    } else {
      //
      await AuthServices.logout();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => SplashPage()),
        (route) => false,
      );
    }
  }
}
