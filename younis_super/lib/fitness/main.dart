// import 'dart:async';
// import 'dart:convert';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';
// // import 'package:fuodz/client/models/address.dart';
// import 'package:fuodz/client/models/coordinates.dart';
// import 'package:fuodz/client/models/address.dart';
// import 'package:fuodz/client/models/coordinates.dart';
// import 'package:flutter/material.dart'; 
// import 'package:fuodz/fitness/utils/app_colors.dart';
// import 'package:fuodz/fitness/store/NotificationStore/NotificationStore.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
// import 'package:fuodz/fitness/extensions/system_utils.dart';
// import 'package:fuodz/fitness/store/app_store.dart';
// import 'app_theme.dart';
// import 'extensions/common.dart';
// import 'extensions/constants.dart';
// import 'extensions/decorations.dart';
// import 'extensions/shared_pref.dart';
// import 'language/app_localizations.dart';
// import 'language/base_language.dart';
// import 'models/language_data_model.dart';
// import 'models/progress_setting_model.dart';
// import 'network/rest_api.dart';
// import 'screens/no_internet_screen.dart';
// import 'screens/splash_screen.dart';
// import 'store/UserStore/UserStore.dart';
// import 'utils/app_common.dart';
// import 'utils/app_config.dart';
// import 'utils/app_constants.dart';
// import 'package:awesome_notifications/awesome_notifications.dart';
// import 'package:get/get.dart';


// AppStore appStore = Get.put(AppStore());
// UserStore userStore = Get.put(UserStore());
// NotificationController notificationStore = Get.put(NotificationController());

// late SharedPreferences sharedPreferences;
// final navigatorKey = GlobalKey<NavigatorState>();
// // late BaseLanguage languages;
// List<LanguageDataModel> localeLanguageList = [];
// LanguageDataModel? selectedLanguageDataModel;

// Future<void> initialize({
//   List<LanguageDataModel>? aLocaleLanguageList,
//   String? defaultLanguage,
// }) async {
//   localeLanguageList = aLocaleLanguageList ?? [];
//   selectedLanguageDataModel = getSelectedLanguageModel(defaultLanguage: defaultLanguage);
// }

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   sharedPreferences = await SharedPreferences.getInstance();

//   await initialize(aLocaleLanguageList: languageList());
//   appStore.setLanguage(DEFAULT_LANGUAGE);

//   // Initialize Firebase
//   await Firebase.initializeApp().then((value) {
//     FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
//   });

//   // Other initializations
//   setLogInValue();
//   defaultAppButtonShapeBorder = RoundedRectangleBorder(borderRadius: radius(defaultAppButtonRadius));
//   // oneSignalData();

//   // Initialize Notifications
//   await AwesomeNotifications().initialize(
//     null,
//     [
//       NotificationChannel(
//         channelKey: 'basic_channel',
//         channelName: 'Basic Notifications',
//         channelDescription: 'Basic Notification Channel',
//         defaultColor: primaryColor,
//         playSound: true,
//         importance: NotificationImportance.High,
//         locked: true,
//         enableVibration: true,
//       ),
//       NotificationChannel(
//         channelKey: 'scheduled_channel',
//         channelName: 'Scheduled Notifications',
//         channelDescription: 'Scheduled Notification Channel',
//         defaultColor: primaryColor,
//         locked: true,
//         importance: NotificationImportance.High,
//         playSound: true,
//         enableVibration: true,
//       ),
//     ],
//   );

//   // Set theme
//   setTheme();

//   // Load progress settings if available
//   if (!getStringAsync(PROGRESS_SETTINGS_DETAIL).isEmptyOrNull) {
//     userStore.addAllProgressSettingsListItem(jsonDecode(getStringAsync(PROGRESS_SETTINGS_DETAIL)).map<ProgressSettingModel>((e) => ProgressSettingModel.fromJson(e)).toList());
//   } else {
//     userStore.addAllProgressSettingsListItem(progressSettingList());
//   }

//   runApp(MyApp());
// }

// Future<void> updatePlayerId() async {
//   Map req = {
//     "player_id": getStringAsync(PLAYER_ID),
//     "username": getStringAsync(USERNAME),
//     "email": getStringAsync(EMAIL),
//   };
//   await updateProfileApi(req).then((value) {
//     //
//   }).catchError((error) {
//     //
//   });
// }

// class MyApp extends StatelessWidget {
//   static String tag = '/MyApp';

//   @override
//   Widget build(BuildContext context) {
//     // Access the appStore using Get.find()
//     final appStore = Get.find<AppStore>();

//     return Obx(() {
//       return GetMaterialApp(
//         title: APP_NAME,
//         navigatorKey: navigatorKey,
//         debugShowCheckedModeBanner: false,
//         scrollBehavior: SBehavior(),
//         theme: AppTheme.lightTheme,
//         darkTheme: AppTheme.darkTheme,
//         themeMode: appStore.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
//         localizationsDelegates: [
//           // AppLocalizations(),
//           GlobalMaterialLocalizations.delegate,
//           GlobalWidgetsLocalizations.delegate,
//           GlobalCupertinoLocalizations.delegate,
//         ],
//         localeResolutionCallback: (locale, supportedLocales) => locale,
//         locale: Locale(appStore.selectedLanguageCode.value),
//         // home: SplashScreen(),
//       );
//     });
//   }
// }

// class MyAppState extends GetxController {
//   late StreamSubscription<ConnectivityResult> _connectivitySubscription;
//   var isCurrentlyOnNoInternet = false.obs;

//   @override
//   void onInit() {
//     super.onInit();
//     _connectivitySubscription = Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
//       if (result == ConnectivityResult.none) {
//         log('Not connected');
//         isCurrentlyOnNoInternet.value = true;
//         Get.to(() => NoInternetScreen());
//       } else {
//         if (isCurrentlyOnNoInternet.value) {
//           Get.back();
//           isCurrentlyOnNoInternet.value = false;
//           toast('Internet is connected.');
//         }
//         log('Connected');
//       }
//     });
//   }

//   @override
//   void onClose() {
//     _connectivitySubscription.cancel();
//     super.onClose();
//   }
// }

