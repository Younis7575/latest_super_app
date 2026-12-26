// // ignore_for_file: prefer_const_constructors, deprecated_member_use
// import 'package:fuodz/carlink/screen/gerneral_support/Applanguage_screen.dart';
// import 'package:fuodz/carlink/screen/login_flow/splash_screen.dart';
// import 'package:fuodz/carlink/utils/Dark_lightmode.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:fuodz/carlink/helpar/get_di.dart' as di;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'Localmodal_screen.dart';
// import 'firebase_options.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   await di.init();
//   await GetStorage.init();
  
//   final prefs = await SharedPreferences.getInstance();
  
//   // Initialize LocaleModel with prefs using Get.put
//   Get.put(LocaleModel(prefs));
//   // Initialize ColorNotifire as a GetX controller
//   Get.put(ColorNotifire());

//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       translations: LocalString(),
//       locale: Get.find<LocaleModel>().locale,
//       theme: ThemeData(
//         useMaterial3: false,
//         splashColor: Colors.transparent,
//         highlightColor: Colors.transparent,
//         hoverColor: Colors.transparent,
//         dividerColor: Colors.transparent,
//         fontFamily: 'Nunito_regular',
//         primaryColor: const Color(0xff1347FF),
//         colorScheme: ColorScheme.fromSwatch().copyWith(
//           primary: const Color(0xff194BFB),
//         ),
//       ),
//       home: const SplashScreen(),
//     );
//   }
// }






// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   await di.init();
//   await GetStorage.init();
//   // OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
//   // OneSignal.initialize("****************");
//   // OneSignal.Notifications.requestPermission(true);
//   final prefs = await SharedPreferences.getInstance();
//   runApp(MyApp(
//     prefs: prefs,
//   ));
// }

// class MyApp extends StatelessWidget {
//   final SharedPreferences _prefs;
//   const MyApp({super.key, required SharedPreferences prefs}): _prefs = prefs;

//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => ColorNotifire()),
//         ChangeNotifierProvider(create: (context) => LocaleModel(_prefs)),
//       ],
//       child: Consumer<LocaleModel>  (
//         builder: (context, localeModel, child) {
//           return GetMaterialApp(
//             debugShowCheckedModeBanner: false,
//             translations: LocalString(),
//             locale: localeModel.locale,
//             theme: ThemeData(
//                 useMaterial3: false,
//                 splashColor: Colors.transparent,
//                 highlightColor: Colors.transparent,
//                 hoverColor: Colors.transparent,
//                 dividerColor: Colors.transparent,
//                 fontFamily: 'Nunito_regular',
//                 primaryColor: const Color(0xff1347FF),
//                 colorScheme: ColorScheme.fromSwatch().copyWith(
//                   primary: const Color(0xff194BFB),
//                 ),
//             ),
//             home: const SplashScreen(),
//           );
//         },
//       ),
//     );
//   }
// }



