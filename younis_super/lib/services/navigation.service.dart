import 'package:flutter/material.dart';
import 'package:fuodz/Learning/widgets/navbar/learning_Bottom_screen.dart';
import 'package:fuodz/Twitter/main.dart';
import 'package:fuodz/Youtube/screens/youtube_dashboard_screen.dart'; 
import 'package:fuodz/betting/app/modules/home/bindings/home_binding.dart';
import 'package:fuodz/betting/app/modules/home/controllers/home_controller.dart';
import 'package:fuodz/betting/app/modules/home/views/home_view.dart';
import 'package:fuodz/calendar/calendar_dashboard.dart';
import 'package:fuodz/chatbot/chatbot_view_screen.dart';
import 'package:fuodz/client/models/product.dart';
import 'package:fuodz/client/models/search.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/connectify/controllers/connectify_bottom_bar_controller.dart';
import 'package:fuodz/connectify/view/BottomBarData/connectify_bottom_bar.dart';
import 'package:fuodz/consulting/user/controllers/all_events_controller.dart';
import 'package:fuodz/consulting/user/controllers/all_featured_lawyers_controller.dart';
import 'package:fuodz/consulting/user/controllers/all_law_firms_controller.dart';
import 'package:fuodz/consulting/user/controllers/all_top_rated_lawyers_controller.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import 'package:fuodz/consulting/user/controllers/lawyer_appointment_types_controller.dart';
import 'package:fuodz/consulting/api_services/get_service.dart';
import 'package:fuodz/consulting/api_services/post_service.dart';
import 'package:fuodz/consulting/api_services/urls.dart';
import 'package:fuodz/consulting/user/controllers/lawyer_main_categories_controller.dart';
import 'package:fuodz/consulting/user/repositories/all_featured_lawyers_repo.dart';
import 'package:fuodz/consulting/user/repositories/all_law_firms_repo.dart';
import 'package:fuodz/consulting/user/repositories/all_lawyers_repo.dart';
import 'package:fuodz/consulting/user/repositories/all_top_rated_lawyers_repo.dart';
import 'package:fuodz/ebook/home_view.dart';
import 'package:fuodz/fitness/screens/dashboard_screen.dart';
import 'package:fuodz/hot_or_not/hot_or_not_dashboard.dart';
import 'package:fuodz/live_television/screens/tv_dashboard_screen.dart'; 
import 'package:fuodz/podcast/podcast_dashboard.dart';
import 'package:fuodz/raddit/radit_dashboard_screen.dart';
import 'package:fuodz/search_engine/sarch_enginer_home_screen.dart'; 
import 'package:fuodz/social/util/shared_prefs.dart'; 
import 'package:fuodz/insta/main.dart';
import 'package:fuodz/news/home.dart';
import 'package:fuodz/news/news_controller.dart';
import 'package:fuodz/services/auth.service.dart'; 
import 'package:fuodz/services/mini_apps.service.dart';
import 'package:fuodz/astrology/views/home_page.dart';
import 'package:fuodz/spotify/pages/music.dart';
import 'package:fuodz/spotify/utils/constant.dart' as spotify;
import 'package:fuodz/weather/provider/weather_provider.dart';
import 'package:fuodz/weather/screens/home_screen.dart';
import 'package:fuodz/zoom/zoom_dashboard.dart';
import 'package:get/get.dart';
import 'package:fuodz/consulting/user/controllers/all_lawyers_controller.dart';
import 'package:fuodz/consulting/widgets/bottom_navigation_widget.dart';
import 'package:fuodz/fundraising/views/screens/navabrbundung/funding_bottombar_controller.dart';
import 'package:fuodz/fundraising/views/screens/navabrbundung/funding_bottombar_view.dart';
import 'package:fuodz/client/views/pages/auth/login.page.dart';
import 'package:fuodz/client/views/pages/booking/booking.page.dart';
import 'package:fuodz/client/views/pages/commerce/commerce.page.dart';
import 'package:fuodz/client/views/pages/food/food.page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fuodz/client/views/pages/grocery/grocery.page.dart';
import 'package:fuodz/client/views/pages/parcel/parcel.page.dart';
import 'package:fuodz/client/views/pages/pharmacy/pharmacy.page.dart';
import 'package:fuodz/hub/hub_page.dart';
import 'package:fuodz/client/views/pages/product/amazon_styled_commerce_product_details.page.dart';
import 'package:fuodz/client/views/pages/product/product_details.page.dart';
import 'package:fuodz/client/views/pages/search/product_search.page.dart';
import 'package:fuodz/client/views/pages/search/search.page.dart';
import 'package:fuodz/client/views/pages/search/service_search.page.dart';
import 'package:fuodz/client/views/pages/service/service.page.dart';
import 'package:fuodz/client/views/pages/taxi/taxi.page.dart';
import 'package:fuodz/client/views/pages/vendor/vendor.page.dart';
import 'package:fuodz/streaming/controller/player_base_controller.dart';
import 'package:fuodz/streaming/screen/dashboard_screen/dashboard_screen.dart';
import 'package:fuodz/streaming/screen/home_screen/home_screen_controller.dart';
import 'package:fuodz/streaming/screen/saved_screen/saved_screen_controller.dart';
import 'package:fuodz/zocdoc/tab_bar.dart';
import 'package:velocity_x/velocity_x.dart';
import '../carlink/screen/bottombar/carinfo_screeen.dart';
import '../tickets/ui/bottom_bar/bottom_bar_controller.dart';
import '../tickets/ui/bottom_bar/bottom_bar_view.dart';
import '../tickets/ui/bottom_bar/bottom_binding.dart';

class NavigationService {
  static pageSelected(
    VendorType vendorType, {
    required BuildContext context,
    bool loadNext = true,
  }) async {
    Widget nextpage = vendorTypePage(
      vendorType,
      context: context,
    );

    //
    if (vendorType.authRequired && !AuthServices.authenticated()) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LoginPage(
            required: true,
          ),
        ),
      );

      if (result == null || !result) {
        return;
      }
    }

    // if (vendorType.authRequired && !AuthServices.authenticated()) {
    //   final result = await context.push(
    //     (context) => LoginPage(
    //       required: true,
    //     ),
    //   );
    //   //
    //   if (result == null || !result) {
    //     return;
    //   }
    // }
    //
    if (loadNext) {
      final sharedPreferences = await SharedPreferences.getInstance();
      Get.lazyPut(() => sharedPreferences, fenix: true);
      SharedPrefs().setAppName(vendorType.name);
      SharedPrefs().setAppId(vendorType.id);

      if (vendorType.isHub) {
        Get.to(() => HubPage(vendorType.slug, vendorType.name));
      } else if (MiniAppsService.slugs.contains(vendorType.slug)) {
        await MiniAppsService.open(vendorType);
      } else if (vendorType.slug == 'betting') {
      
        Get.put(HomeController());
        Get.to(() => HomeView(), binding: HomeBinding());
      } else if (vendorType.slug == 'news') {
        Get.put(NewsController());
        Get.to(() => NewsHomeScreen());
      } 
          else if (vendorType.slug == 'banking') {
        Get.to(() => TVDashboardScreen(vendorType));
      }
      
      // else if (vendorType.slug == 'banking') {
      //   Get.lazyPut(() => ApiClient(sharedPreferences: Get.find()));
      //   // Get.lazyPut(() => GeneralSettingRepo(apiClient: Get.find()));
      //   Get.put(HomeRepo(apiClient: Get.find()));
      //   // Get.put(BankingHomeController(
      //   //     repo: Get.find(), generalSettingRepo: Get.find()));

      //   Get.to(() => const BankingBottomNavBar());
      // } 
      else if (vendorType.slug == 'consulting') {
       
        Get.put(GeneralController());
        Get.put(AllLawyersController());

        Get.put(LawyerMainCategoriesController());

        Get.put(SearchController());
        Get.put(AllEventsController());
        Get.put(AllFeaturedLawyersController());
        Get.put(AllTopRatedLawyersController());

        Get.put(AllLawFirmsController());
        Get.put(LawyerAppointmentTypesController());
        postMethod(
            context, '$getAllLawyers?page=1', null, false, getAllLawyersRepo);
        // Get All Featured Lawyers on Home Page
        getMethod(context, getFeaturedLawyers, {'limit': 10}, false,
            getAllFeaturedLawyersRepo);
        // Get All Top Rated Lawyers on Home Page
        getMethod(context, getTopRatedLawyers, {'limit': 10}, false,
            getAllTopRatedLawyersRepo);
        // postMethod(
        // context, '$getAllEvents?page=1', null, false, getAllEventsRepo);
        postMethod(
            context, '$getAllLawFirms?page=1', null, false, getAllLawFirmsRepo);

        Get.to(() => ConsultingBottomNavigationWidget());

      } else if (vendorType.slug == 'weather') {
        Get.lazyPut(() => WeatherController());
        Get.to(() => WeatherHomeScreen());
      } 
      else if (vendorType.slug == 'fundraising') {
        Get.lazyPut(() => FundingBottomBarController());
        Get.to(() => FundingBottomBarScreen()); 
      } 
      else if (vendorType.slug == 'ticket') {
        Get.put(BottomBarController());
        Get.to(() => TicketBottomBar(), binding: TicketBottomBarBinding());
      } else if (vendorType.slug == 'streaming') {
        Get.put(VideoHomeScreenController());
        Get.put(PlayerBaseController());
        Get.put(SavedScreenController());
        Get.to(() => StreamingDashboardScreen());
      } else if (vendorType.slug == 'ebook') {
        // Get.put(BookCategoryController());
        Get.to(() => EbookHomeScreen());
      } else if (vendorType.slug == 'astrology') {
        Get.to(() => AstrologyHomePage());
      } else if (vendorType.slug == 'social') {
        // Get.put(VideoHomeScreenController());
        // Get.put(PlayerBaseController());
        // Get.put(SavedScreenController());
        // Get.put(ConnectifyBottomBarView());
        Get.put(ConnectifyBottomBarController());
        Get.to(() => ConnectifyBottomBarView());
      }

      /// added by Younis
      // else if (vendorType.slug == 'Instagram') {
      //   Get.put(TabBarController());
      //   Get.to(() => TabBarScreen());
      // } 
      //else if (vendorType.slug == 'Fitness') {
      //   Get.put(DashboardController());
      //   Get.to(() => DashboardScreen());
      // }
      else if (vendorType.slug == 'parking') {
        // Get.put(TabBarController());
        // Get.to(() => ParkingRoleSelectionScreen(vendorType));
      }
      // twitter
        // Get.put(SearchDashboardScreen(vendorType));
        //   Get.put(SearchDashboardController());
      else if (vendorType.slug == 'e_school') {
        Get.to(() => SearchDashboardScreen(vendorType));
      }
      else if (vendorType.slug == 'twitter') {
        Get.to(() => MyTwitterPage(vendorType));
      }
      //  Learning app BileListHomeScreen
      // else if (vendorType.slug == 'fitness') {
      //   Get.to(() => LearningBottomNavigationBar(vendorType));
      // }
      else if (vendorType.slug == 'language') {
        Get.to(() => LearningBottomNavigationBar(vendorType));
      }
      

      // Youtube
      else if (vendorType.slug == 'youtube') {
        Get.to(() => YoutubeDashboardScreen(vendorType));
      }
      //   // Raddit
      //  else if (vendorType.slug == 'youtube') {
      //   Get.to(() => RadditBottomScreen(vendorType));
      // }
      // interior design
      // else if (vendorType.slug == 'decoration') {
      //   Get.to(() => InteriorBottomNavScreen(vendorType));
      // }
      // NFT
      //  else if (vendorType.slug == 'youtube') {
      //   Get.to(() => NftBottomNavScreen(vendorType));
      // }
      //rental
      // else if (vendorType.slug == 'bike_rental') {
      //   Get.to(() => RentalBottomBarScreen(vendorType));
      // }
      else if (vendorType.slug == 'slug1') {
        Get.to(() => RaditDashboardScreen(vendorType)); 
      } 
        else if (vendorType.slug == 'slug2') {
        // Get.to(() => CalendardashboardScreen(vendorType)); 
      } 
          else if (vendorType.slug == 'slug3') {
        Get.to(() => HotOrNotDashboard(vendorType)); 
      } 
      else if (vendorType.slug == 'chatbot') {
        // Get.put(DashboardController());
        Get.to(() => ChatBotChatScreen(vendorType));
      } else if (vendorType.slug == 'social2') {
        // Get.put(DashboardController());
        Get.to(() => MyInstagramPage(vendorType));
      } 
      
      else if (vendorType.slug == 'bike_rental') {
        // Get.put(DashboardController());
        Get.to(() => PodcastDashboardScreen(vendorType));
      }
        else if (vendorType.slug == 'music') {
        // Get.lazyPut(() => FundingBottomBarController());
        // Its player only starts for a signed-in user.
        spotify.Constant.userID = AuthServices.authenticated()
            ? (await AuthServices.getCurrentUser()).id.toString()
            : null;
        Get.to(() => Music(vendorType));

      }
      else if (vendorType.slug == 'doctor') {
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => TabsScreen()));
        // Get.put(TicketDashboardController());
        // Get.to(() => TicketDashboardView(), binding: TicketDashboardBinding());
      } else {
        context.nextPage(nextpage);
      }
    }
  }

  static Widget vendorTypePage(
    VendorType vendorType, {
    required BuildContext context,
  }) {
    Widget homeView = VendorPage(vendorType);
    switch (vendorType.slug) {
      case "parcel":
        homeView = ParcelPage(vendorType);
        break;
      case "grocery":
        homeView = GroceryPage(vendorType);
        break;
      case "food":
        homeView = FoodPage(vendorType);
        break;
      case "pharmacy":
        homeView = PharmacyPage(vendorType);
        break;
      case "service":
        homeView = ServicePage(vendorType);
        break;
      case "booking":
        homeView = BookingPage(vendorType);
        break;
      case "taxi":
        homeView = TaxiPage(vendorType);
        break;
      case "commerce":
        homeView = CommercePage(vendorType);
        break;
      case "betting":
        homeView = CommercePage(vendorType);
        break;
      case "fitness":
        homeView = FitnessDashboardScreen(vendorType);
        break;
      case "chatbot":
        homeView = ChatBotChatScreen(vendorType);
        break;
      default:
        homeView = VendorPage(vendorType);
        break;
    }
    return homeView;
  }

  ///special for product page
  Widget productDetailsPageWidget(Product product) {
    if (!product.vendor.vendorType.isCommerce) {
      return ProductDetailsPage(
        product: product,
      );
    } else {
      return AmazonStyledCommerceProductDetailsPage(
        product: product,
      );
    }
  }

  //
  Widget searchPageWidget(Search search) {
    if (search.vendorType == null) {
      return SearchPage(search: search);
    }
    //
    if (search.vendorType!.isProduct) {
      return ProductSearchPage(search: search);
    } else if (search.vendorType!.isService) {
      return ServiceSearchPage(search: search);
    } else {
      return SearchPage(search: search);
    }
  }
}

