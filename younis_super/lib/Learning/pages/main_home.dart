// import 'package:adaptive_theme/adaptive_theme.dart';
// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:fuodz/Learning/cubit/index_cubit.dart';
// import 'package:fuodz/Learning/pages/about.dart';
// import 'package:fuodz/Learning/pages/explore/explore.dart';
// import 'package:fuodz/Learning/pages/favorite.dart';
// import 'package:fuodz/Learning/pages/home.dart';
// import 'package:fuodz/Learning/widgets/navbar/navbar.dart';
// import 'package:adaptive_theme/adaptive_theme.dart';

// class MainHome extends StatefulWidget {
//   final AdaptiveThemeMode? savedThemeMode;

//   const MainHome({
//     super.key,
//     this.savedThemeMode,
//   });

//   @override
//   State<MainHome> createState() => _MainHomeState();
// }

// class _MainHomeState extends State<MainHome> {
//   late PageController _pageController;
//   DateTime? currentBackPressTime;

//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController();
//   }

//   bool _onBackPressed(bool canPop) {
//     DateTime now = DateTime.now();
//     if (currentBackPressTime == null ||
//         now.difference(currentBackPressTime!) > const Duration(seconds: 2)) {
//       currentBackPressTime = now;
//       Fluttertoast.showToast(
//         msg: "Press back again to exit",
//         toastLength: Toast.LENGTH_SHORT,
//         gravity: ToastGravity.BOTTOM,
//       );
//       canPop = false;
//     } else {
//       canPop = true;
//     }
//     return canPop;
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       onPopInvoked: _onBackPressed,
//       child: AdaptiveTheme(
//         light: ThemeData.light(),
//         dark: ThemeData.dark(),
//         initial: widget.savedThemeMode ?? AdaptiveThemeMode.light,
//         builder: (theme, darkTheme) => BlocProvider(
//           create: (context) => IndexCubit(),
//           child: BlocBuilder<IndexCubit, int>(
//             builder: (context, index) {
//               return Scaffold(
//                 body: PageView(
//                   controller: _pageController,
//                   children: const [
//                     MyHomePage(),
//                     ExplorePage(),
//                     FavoritePage(),
//                     AboutPage(),
//                   ],
//                   onPageChanged: (index) {
//                     context.read<IndexCubit>().changeIndex(index);
//                   },
//                 ),
//                 bottomNavigationBar:
//                     BottomNavBar(pageController: _pageController),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }
