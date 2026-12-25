
import 'package:flutter/foundation.dart';
import 'package:fuodz/E-School/app/appLocalization.dart';
import 'package:fuodz/E-School/app/routes.dart';
import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/notificationSettingsCubit.dart';
import 'package:fuodz/E-School/data/repositories/authRepository.dart';
import 'package:fuodz/E-School/data/repositories/settingsRepository.dart';
import 'package:fuodz/E-School/ui/styles/colors.dart';
import 'package:fuodz/E-School/utils/appLanguages.dart';
import 'package:fuodz/E-School/utils/hiveBoxKeys.dart';
import 'package:fuodz/E-School/utils/notificationUtility.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:get/get.dart';

// Import your controllers here
// ... other controllers

Future<void> initializeApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Register the license of the font
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['google_fonts'], license);
  });

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await Firebase.initializeApp();
  await NotificationUtility.initializeAwesomeNotification();
  await Hive.initFlutter();
  await Hive.openBox(showCaseBoxKey);
  await Hive.openBox(authBoxKey);
  await Hive.openBox(settingsBoxKey);
  await Hive.openBox(studentSubjectsBoxKey);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Preloading some of the images
    precacheImage(
      AssetImage(UiUtils.getImagePath("upper_pattern.png")),
      context,
    );

    precacheImage(
      AssetImage(UiUtils.getImagePath("lower_pattern.png")),
      context,
    );

    // Register controllers with GetX
    Get.put(AuthController(AuthRepository()));
    Get.put(NotificationSettingsController(SettingsRepository()));
    // ... register other controllers

    return GetMaterialApp(
      navigatorKey: UiUtils.rootNavigatorKey,
      theme: Theme.of(context).copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
        scaffoldBackgroundColor: pageBackgroundColor,
        colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: primaryColor,
              onPrimary: onPrimaryColor,
              secondary: secondaryColor,
              background: backgroundColor,
              error: errorColor,
              onSecondary: onSecondaryColor,
              onBackground: onBackgroundColor,
            ),
      ),
      locale: Get.locale,
      localizationsDelegates: const [
        AppLocalization.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: appLanguages.map((appLanguage) {
        return UiUtils.getLocaleFromLanguageCode(
          appLanguage.languageCode,
        );
      }).toList(),
      debugShowCheckedModeBanner: false,
      initialRoute: Routes.splash,
      onGenerateRoute: Routes.onGenerateRouted,
    );
  }
}
