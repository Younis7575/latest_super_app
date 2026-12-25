import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fuodz/spotify/pages/home.dart';
import 'package:fuodz/spotify/pages/musicdetails.dart';
import 'package:fuodz/spotify/utils/musicmanager.dart';
import 'package:fuodz/spotify/utils/utils.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import '../spotify_controller/general_controler.dart';
import '../spotify_controller/profile_controler.dart';
import '../utils/adhelper.dart';
import '../utils/color.dart';
import '../utils/constant.dart';
import '../utils/sharedpre.dart';
import '../utils/strings.dart';
import 'audiobook.dart';
import 'music.dart';
import 'novel.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'threads.dart';

ValueNotifier<AudioPlayer?> currentlyPlaying = ValueNotifier(null);
const double playerMinHeight = kIsWeb ? 100 : 70;
const miniplayerPercentageDeclaration = 0.7;

class SpotifyBottomBar extends StatefulWidget {
  const SpotifyBottomBar(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  //onst SpotifyBottomBar({super.key});

  @override
  State<SpotifyBottomBar> createState() => SpotifyBottomBarState();
}

class SpotifyBottomBarState extends State<SpotifyBottomBar> {
  SharedPre sharedPre = SharedPre();
  int selectedIndex = 0;
  DateTime? currentBackPressTime;

  static List<Widget> widgetOptions = <Widget>[
    const Home(pageName: ""),
    // const AudioBooks(
    //   pageName: '',
    // ),
    const Novel(
      pageName: '',
    ),
    const Threads(),
    // const Music(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getData();
    });
  }

  _getData() async {
    musicManager = MusicManager(context);
    final generalsetting = Get.put(GeneralController());
    // final profilecontroler = Get.put(ProfileController());
    if (Constant.userID != null) {
      // await profilecontroler.getProfile(context);
    } else {
      Utils.updatePremium("0");
      Utils.loadAds(context);
    }
    if (!mounted) return;
    await generalsetting.generalSettingModel();
    Future.delayed(Duration.zero).then((value) {
      if (!mounted) return;
      setState(() {});
    });
  }

  void _onItemTapped(int index) {
    AdHelper.showFullscreenAd(context, Constant.interstialAdType, () async {
      setState(() {
        selectedIndex = index;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // return PopScope(
    //   onPopInvoked: (didPop) {
    //     onBackPressed();
    //   },
    return Scaffold(
      // resizeToAvoidBottomInset: false,
      body:
          // Column(children: [
          widgetOptions[selectedIndex],

      // Text("Hello")
      // selectedIndex == 3
      //     ? const SizedBox.shrink()
      //     : Align(
      //         alignment: Alignment.bottomCenter,
      //         child:
      // Utils.buildMusicPanel(context)
      // ]
      // ),

      bottomNavigationBar: BottomAppBar(
        color: appBgColor,
        padding: const EdgeInsets.all(5),
        elevation: 5,
        child: BottomNavigationBar(
          backgroundColor: appBgColor,
          selectedLabelStyle: GoogleFonts.montserrat(
            fontSize: 10,
            fontStyle: FontStyle.normal,
            fontWeight: FontWeight.w500,
            color: primaryDark,
          ),
          unselectedLabelStyle: GoogleFonts.montserrat(
            fontSize: 10,
            fontStyle: FontStyle.normal,
            fontWeight: FontWeight.w500,
            color: primaryDark,
          ),
          selectedFontSize: 12,
          unselectedFontSize: 12,
          elevation: 5,
          currentIndex: selectedIndex,
          unselectedItemColor: gray,
          selectedItemColor: primaryDark,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              backgroundColor: black,
              label: bottomView1,
              activeIcon: _buildBottomNavIcon(
                  iconData: Icons.home, iconColor: primaryDark),
              icon: _buildBottomNavIcon(iconData: Icons.home, iconColor: gray),
            ),
            BottomNavigationBarItem(
              backgroundColor: black,
              label: bottomView2,
              activeIcon: _buildBottomNavIcon(
                  iconData: Icons.library_books, iconColor: primaryDark),
              icon: _buildBottomNavIcon(
                  iconData: Icons.library_books, iconColor: gray),
            ),
            BottomNavigationBarItem(
              backgroundColor: black,
              label: bottomView3,
              activeIcon: _buildBottomNavIcon(
                  iconData: Icons.book, iconColor: primaryDark),
              icon: _buildBottomNavIcon(iconData: Icons.book, iconColor: gray),
            ),
            BottomNavigationBarItem(
              backgroundColor: black,
              label: bottomView4,
              activeIcon: _buildBottomNavIcon(
                  iconData: Icons.forum, iconColor: primaryDark),
              icon: _buildBottomNavIcon(iconData: Icons.forum, iconColor: gray),
            ),
            BottomNavigationBarItem(
              backgroundColor: black,
              label: bottomView5,
              activeIcon: _buildBottomNavIcon(
                  iconData: Icons.music_note, iconColor: primaryDark),
              icon: _buildBottomNavIcon(
                  iconData: Icons.music_note, iconColor: gray),
            ),
          ],
          onTap: _onItemTapped,
        ),
      ),
    );
  }

  Widget _buildBottomNavIcon({
    required IconData iconData,
    required Color? iconColor,
  }) {
    return Align(
      alignment: Alignment.center,
      child: Icon(
        iconData,
        size: 24, // Adjust size as needed
        color: iconColor,
      ),
    );
  }

  Future<bool> onBackPressed() async {
    if (selectedIndex == 0) {
      DateTime now = DateTime.now();
      if (currentBackPressTime == null ||
          now.difference(currentBackPressTime!) > const Duration(seconds: 2)) {
        currentBackPressTime = now;
        Utils.showSnackbar(context, "", "exit_warning", true);
        return Future.value(false);
      }
      SystemNavigator.pop();
      return Future.value(true);
    } else {
      _onItemTapped(0);
      return Future.value(false);
    }
  }
}
