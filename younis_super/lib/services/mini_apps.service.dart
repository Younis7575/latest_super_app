import 'dart:convert';

import 'package:fuodz/Bike/pages/bike_bottom_screen.dart';
import 'package:fuodz/E-School/app/school_app.dart';
import 'package:fuodz/Interior_Design/screens/interior_nav_bar.dart';
import 'package:fuodz/banking/data/controller/home/home_controller.dart';
import 'package:fuodz/banking/data/repo/home/home_repo.dart';
import 'package:fuodz/banking/data/services/api_service.dart';
import 'package:fuodz/banking/views/screens/home/banking_bootom_bar.dart';
import 'package:fuodz/bike_rental/helpar/get_di.dart' as rental_di;
import 'package:fuodz/bike_rental/screen/bottombar/bottombar_screen.dart'
    as rental;
import 'package:fuodz/calendar/calendar_dashboard.dart';
import 'package:fuodz/carlink/helpar/get_di.dart' as carlink_di;
import 'package:fuodz/carlink/screen/bottombar/bottombar_screen.dart'
    as carlink;
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/fitness/screens/dashboard_screen.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/zoom/zoom_dashboard.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// First screens of the mini apps that used to be stand-alone apps, together
/// with the set-up their own `main()` did (without runApp / Firebase, which the
/// super app has already done).
class MiniAppsService {
  static const slugs = {
    'mobile_banking',
    'fitness',
    'calendar',
    'zoom',
    'interior_design',
    'bike',
    'vehicle_rental',
    'carlink',
    'school',
  };

  static Future<void> open(VendorType vendorType) async {
    switch (vendorType.slug) {
      case 'mobile_banking':
        // SharedPreferences is registered by NavigationService.pageSelected
        Get.lazyPut(() => ApiClient(sharedPreferences: Get.find()),
            fenix: true);
        Get.lazyPut(() => HomeRepo(apiClient: Get.find()), fenix: true);
        Get.lazyPut(() => BankingHomeController(repo: Get.find()), fenix: true);
        Get.to(() => const BankingBottomNavBar());
        break;
      case 'fitness':
        Get.to(() => FitnessDashboardScreen(vendorType));
        break;
      case 'calendar':
        Get.to(() => CalendardashboardScreen(vendorType));
        break;
      case 'zoom':
        Get.to(() => ZoomDashboardScreen(vendorType));
        break;
      case 'interior_design':
        Get.to(() => InteriorBottomNavScreen(vendorType));
        break;
      case 'bike':
        Get.to(() => BileBottomNavScreen(vendorType));
        break;
      case 'vehicle_rental':
        await GetStorage.init();
        await rental_di.init();
        await _saveRentalUser();
        Get.to(() => rental.CarRentalBottomBarScreen(vendorType));
        break;
      case 'carlink':
        await GetStorage.init();
        await carlink_di.init();
        await _saveRentalUser();
        Get.to(() => carlink.RentalBottomBarScreen(vendorType));
        break;
      case 'school':
        await SchoolApp.init();
        Get.to(() => const SchoolApp());
        break;
    }
  }

  /// Carlink and vehicle rental read the signed-in user from the 'UserLogin'
  /// preference, which their own login screen used to write.
  static Future<void> _saveRentalUser() async {
    Map<String, dynamic> login = {'id': '0', 'name': 'Guest', 'email': ''};
    if (AuthServices.authenticated()) {
      final user = await AuthServices.getCurrentUser();
      login = {
        'id': user.id.toString(),
        'name': user.name,
        'email': user.email,
        'mobile': user.phone,
        'ccode': user.countryCode ?? '',
      };
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('UserLogin', json.encode(login));
    // Their text is white like the rest of the app, so they start dark. The switch in their profile still works.
    if (prefs.getBool('setIsDark') == null) {
      await prefs.setBool('setIsDark', true);
    }
  }
}
