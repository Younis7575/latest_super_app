import 'package:get/get.dart';
import 'package:fuodz/betting/app/modules/upcoming_bet_details_screen/bindings/bet_details_binding.dart';
import 'package:fuodz/betting/app/modules/upcoming_bet_details_screen/views/bet_details_view.dart';
import '../modules/bet_comment_screen/bindings/bet_comment_screen_binding.dart';
import '../modules/bet_comment_screen/views/bet_comment_screen_view.dart';
import '../modules/bet_details_screen/bindings/bet_details_binding.dart';
import '../modules/bet_details_screen/views/bet_details_screen_view.dart';
import '../modules/bet_participant_list_screen/bindings/bet_parti_binding.dart';
import '../modules/bet_participant_list_screen/views/bet_parti_view.dart';
import '../modules/category_bet_details_screen/bindings/bet_details_binding.dart';
import '../modules/category_bet_details_screen/views/bet_details_screen_view.dart';
import '../modules/category_details_screen/bindings/catedetails_binding.dart';
import '../modules/category_details_screen/views/category_details_view.dart';
import '../modules/category_screen/bindings/category_screen_binding.dart';
import '../modules/category_screen/views/category_screen_view.dart';
import '../modules/create_bet_comment_screen/bindings/create_comment_binding.dart';
import '../modules/create_bet_comment_screen/views/create_comment_view.dart';
import '../modules/dashboard_screen/bindings/dashboard_screen_binding.dart';
import '../modules/dashboard_screen/views/dashboard_screen_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/my_bet_screen/bindings/my_bet_screen_binding.dart';
import '../modules/my_bet_screen/views/my_bet_screen_view.dart';
import '../modules/my_wallet_screen/bindings/my_wallet_screen_binding.dart';
import '../modules/my_wallet_screen/views/my_wallet_screen_view.dart';
import '../modules/news_details_screen/bindings/news_details_binding.dart';
import '../modules/news_details_screen/views/news_details_screen_view.dart';
import '../modules/news_screen/bindings/news_screen_binding.dart';
import '../modules/news_screen/views/news_screen_view.dart';
import '../modules/search_news_screen/bindings/search_news_binding.dart';
import '../modules/search_news_screen/views/search_news_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH_SCREEN;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.DASHBOARD_SCREEN,
      page: () => const DashboardScreenView(),
      binding: DashboardScreenBinding(),
    ),
    GetPage(
      name: _Paths.CATEGORY_SCREEN,
      page: () => const CategoryScreenView(),
      binding: CategoryScreenBinding(),
    ),
    GetPage(
      name: _Paths.CATEGORY_DETAILS_SCREEN,
      page: () => CategoryDetailsScreenView(),
      binding: CategoryDetailsScreenBinding(),
    ),
    GetPage(
      name: _Paths.CATEGORY_BET_DETAILS_SCREEN,
      page: () => const CategoryBetDetailsScreenView(),
      binding: CategoryBetDetailsScreenBinding(),
    ),
    GetPage(
      name: _Paths.BET_DETAILS_SCREEN,
      page: () => const BetDetailsScreenView(),
      binding: BetDetailsScreenBinding(),
    ),
    GetPage(
      name: _Paths.UPCOMING_BET_DETAILS_SCREEN,
      page: () => const UpComingBetDetailsScreenView(),
      binding: UpComingBetDetailsScreenBinding(),
    ),
    GetPage(
      name: _Paths.BET_COMMENT_SCREEN,
      page: () => const BetCommentScreenView(),
      binding: BetCommentScreenBinding(),
    ),
    GetPage(
      name: _Paths.BET_PARTICIPANT_LIST_SCREEN,
      page: () => const BetParticipantListScreenView(),
      binding: BetParticipantListScreenBinding(),
    ),
    GetPage(
      name: _Paths.CREATE_BET_COMMENT_SCREEN,
      page: () => const CreateBetCommentScreenView(),
      binding: CreateBetCommentScreenBinding(),
    ),
    GetPage(
      name: _Paths.MY_WALLET_SCREEN,
      page: () => const MyWalletScreenView(),
      binding: MyWalletScreenBinding(),
    ),
    GetPage(
      name: _Paths.MY_BET_SCREEN,
      page: () => const MyBetScreenView(),
      binding: MyBetScreenBinding(),
    ),
    GetPage(
      name: _Paths.NEWS_SCREEN,
      page: () => const NewsScreenView(),
      binding: NewsScreenBinding(),
    ),
    GetPage(
      name: _Paths.NEWS_DETAILS_SCREEN,
      page: () => NewsDetailsScreenView(),
      binding: NewsDetailsScreenBinding(),
    ),
    GetPage(
      name: _Paths.SEARCH_NEWS_SCREEN,
      page: () => const SearchNewsScreenView(),
      binding: SearchNewsScreenBinding(),
    ),
  ];
}
