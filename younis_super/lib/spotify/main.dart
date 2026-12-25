// import 'dart:io';
// import 'dart:ui';

// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:onesignal_flutter/onesignal_flutter.dart';
// //import 'package:provider/provider.dart';

// import '../social/helper/imports/common_import.dart';
// import 'firebase_options.dart';
// import 'pages/musicdetails.dart';
// import 'pages/notification.dart';
// import 'pages/splash.dart';
// import 'tvpages/webhome.dart';
// import 'utils/color.dart';
// import 'utils/constant.dart';
// import 'utils/musicmanager.dart';

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   if (!kIsWeb) {
//     await MobileAds.instance.initialize();
//   }
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//   await Locales.init([
//     'en',
//     'af',
//     'ar',
//     'de',
//     'es',
//     'fr',
//     'gu',
//     'hi',
//     'id',
//     'nl',
//     'pt',
//     'sq',
//     'tr',
//     'vi'
//   ]);

//   if (!kIsWeb) {
//     OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
//     // Initialize OneSignal
//     OneSignal.initialize(Constant.oneSignalAppId);
//     OneSignal.Notifications.requestPermission(true);
//     OneSignal.Notifications.addPermissionObserver((state) {
//       debugPrint("Has permission ==> $state");
//     });
//     OneSignal.User.pushSubscription.addObserver((state) {
//       debugPrint(
//           "pushSubscription state ==> ${state.current.jsonRepresentation()}");
//     });
//     OneSignal.Notifications.addForegroundWillDisplayListener((event) {
//       /// preventDefault to not display the notification
//       event.preventDefault();
//       // Do async work
//       /// notification.display() to display after preventing default
//       event.notification.display();
//     });
//   }
//   runApp(
//     MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => AvatarProvider()),
//         ChangeNotifierProvider(create: (_) => ChannelSectionProvider()),
//         ChangeNotifierProvider(create: (_) => episodecontroler()),
//         ChangeNotifierProvider(create: (_) => findcontroler()),
//         ChangeNotifierProvider(create: (_) => GeneralController()),
//         ChangeNotifierProvider(create: (_) => HomeController()),
//         ChangeNotifierProvider(create: (_) => PaymentController()),
//         ChangeNotifierProvider(create: (_) => PlayerProvider()),
//         ChangeNotifierProvider(create: (_) => ProfileController()),
//         ChangeNotifierProvider(create: (_) => SearchController()),
//         ChangeNotifierProvider(create: (_) => SectionController()),
//         ChangeNotifierProvider(create: (_) => showDetailscontroler()),
//         ChangeNotifierProvider(create: (_) => SubscriptionCon()),
//         ChangeNotifierProvider(create: (_) => VideoByIDProvider()),
//         ChangeNotifierProvider(create: (_) => VideoDetailsProvider()),
//         ChangeNotifierProvider(create: (_) => WatchlistProvider()),
//         ChangeNotifierProvider(create: (_) => AudioSectionController()),
//         ChangeNotifierProvider(create: (_) => NovelSectionController()),
//         ChangeNotifierProvider(create: (_) => ThreadProvider()),
//         ChangeNotifierProvider(create: (_) => seeAllcontroler()),
//         ChangeNotifierProvider(create: (_) => MusicProvider()),
//         ChangeNotifierProvider(create: (_) => MusicDetailController()),
//         ChangeNotifierProvider(create: (_) => NotificationProvider()),
//         ChangeNotifierProvider(create: (_) => RewardController()),
//       ],
//       child: const MyApp(),
//     ),
//   );
//   SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.landscapeLeft,
//     DeviceOrientation.landscapeRight,
//   ]);
// }

// final RouteObserver<ModalRoute<void>> routeObserver =
//     RouteObserver<ModalRoute<void>>();

// class MyApp extends StatefulWidget {
//   const MyApp({super.key});

//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

//   get WidgetStateProperty => null;

//   @override
//   void initState() {
//     // if (!kIsWeb) Utils.enableScreenCapture();
//     if (!kIsWeb) _getDeviceInfo();
//     musicManager = MusicManager(context);
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Shortcuts(
//       shortcuts: <LogicalKeySet, Intent>{
//         LogicalKeySet(LogicalKeyboardKey.select): const ActivateIntent(),
//         LogicalKeySet(LogicalKeyboardKey.enter): const ActivateIntent(),
//       },
//       child: LocaleBuilder(
//         builder: (locale) => MaterialApp(
//           navigatorKey: navigatorKey,
//           debugShowCheckedModeBanner: false,
//           navigatorObservers: [routeObserver],
//           theme: ThemeData(
//             primaryColor: colorPrimary,
//             primaryColorDark: colorPrimaryDark,
//             primaryColorLight: primaryLight,
//             scaffoldBackgroundColor: appBgColor,
//           ).copyWith(
//             scrollbarTheme: const ScrollbarThemeData().copyWith(
//               thumbColor: WidgetStateProperty.all(white),
//               trackVisibility: WidgetStateProperty.all(true),
//               trackColor: WidgetStateProperty.all(whiteTransparent),
//             ),
//           ),
//           title: Constant.appName,
//           localizationsDelegates: Locales.delegates,
//           supportedLocales: Locales.supportedLocales,
//           locale: locale,
//           localeResolutionCallback:
//               (Locale? locale, Iterable<Locale> supportedLocales) {
//             return locale;
//           },
//           builder: (context, child) {
//             return ResponsiveBreakpoints.builder(
//               child: child!,
//               breakpoints: [
//                 const Breakpoint(start: 0, end: 360, name: MOBILE),
//                 const Breakpoint(start: 361, end: 800, name: TABLET),
//                 const Breakpoint(start: 801, end: 1000, name: DESKTOP),
//                 const Breakpoint(start: 1001, end: double.infinity, name: '4K'),
//               ],
//             );
//           },
//           home: (kIsWeb)
//               ? const WebHome(
//                   pageName: 'home',
//                 )
//               : const Splash(),
//           scrollBehavior: const MaterialScrollBehavior().copyWith(
//             dragDevices: {
//               PointerDeviceKind.mouse,
//               PointerDeviceKind.touch,
//               PointerDeviceKind.stylus,
//               PointerDeviceKind.unknown,
//               PointerDeviceKind.trackpad
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   _getDeviceInfo() async {
//     if (Platform.isAndroid) {
//       DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
//       AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
//       Constant.isTV =
//           androidInfo.systemFeatures.contains('android.software.leanback');
//       debugPrint("isTV =======================> ${Constant.isTV}");
//     }
//   }
// }
