import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'screens/appointment_detail_screen.dart';
import 'screens/appointment_history_screen.dart';
import 'screens/blog_detail_screen.dart';
import 'screens/blogs_screen.dart';
import 'screens/chat_appointment_screen.dart';
import 'screens/event_detail_screen.dart';
import 'screens/events_screen.dart';
import 'screens/law_firm_profile_screen.dart';
import 'screens/law_firms_screen.dart';
import 'screens/lawyer_profile_screen.dart'; 
import 'screens/quick_buy_services_screen.dart';
import 'screens/call_appointment_screen.dart';
import 'screens/wallet_screen.dart';

appRoutes() => [
      GetPage(
          name: '/lawfirmprofilescreen', page: () => LawFirmProfileScreen()),
      GetPage(name: '/lawfirmsscreen', page: () => const LawFirmsScreen()),
      GetPage(
          name: '/lawyerprofilescreen', page: () => LawyerUserProfileScreen()),
      // GetPage(
      //   name: '/lawyersbycategoryscreen',
      //   page: () => const LawyersByCategoryScreen(),
      // ),
      GetPage(
          name: '/callappointmentscreen',
          page: () => const CallAppointmentScreen()),
      GetPage(
          name: '/chatappointmentscreen',
          page: () =>  ChatAppointmentScreen()),
      GetPage(
          name: '/appointmenthistoryscreen',
          page: () => const AppointmentHistoryScreen()),
      GetPage(
          name: '/appointmenthistorydetailscreen',
          page: () => const AppointmentDetailScreen()),
      GetPage(name: '/walletscreen', page: () => const WalletScreen()),
      GetPage(name: '/blogsscreen', page: () => const BlogsScreen()),
      GetPage(name: '/blogdetailscreen', page: () => BlogDetailScreen()),
      GetPage(name: '/eventsscreen', page: () => const EventsScreen()),
      GetPage(name: '/eventdetailscreen', page: () => EventDetailScreen()),
      GetPage(
          name: '/quickbuyservices',
          page: () => const QuickBuyServicesScreen()),
      GetPage(
          name: '/quickbuyservices',
          page: () => const QuickBuyServicesScreen()),
      // GetPage(name: '/videocallscreen', page: () => const JoinChannelVideo()),
      // GetPage(name: '/audiocallscreen', page: () => const JoinChannelAudio()),
    ];

class PageRoutes {
  static const String lawFirmProfileScreen = '/lawfirmprofilescreen';
  static const String lawFirmsScreen = '/lawfirmsscreen';
  static const String lawyerProfileScreen = '/lawyerprofilescreen';
  static const String lawyersByCategoryScreen = '/lawyersbycategoryscreen';
  static const String callAppointmentScreen = '/callappointmentscreen';
  static const String chatAppointmentScreen = '/chatappointmentscreen';

  static const String appointmentHistoryScreen = '/appointmenthistoryscreen';
  static const String appointmentHistoryDetailScreen =
      '/appointmenthistorydetailscreen';
  static const String walletScreen = '/walletscreen';
  static const String blogsScreen = '/blogsscreen';
  static const String blogDetailScreen = '/blogdetailscreen';
  static const String eventsScreen = '/eventsscreen';
  static const String eventDetailScreen = '/eventdetailscreen';

  static const String videoCallScreen = '/videocallscreen';
  static const String audioCallScreen = '/audiocallscreen';
  static const String quickBuyServices = '/quickbuyservices';
  static const String videoCallWaiting = '/quickbuyservices';
  static const String liveChatScreen = '/livechatscreen';

  Map<String, WidgetBuilder> appRoutes() {
    return {
      lawFirmProfileScreen: (context) => LawFirmProfileScreen(),
      lawFirmsScreen: (context) => const LawFirmsScreen(),
      lawyerProfileScreen: (context) => LawyerUserProfileScreen(),
      // lawyersByCategoryScreen: (context) => const LawyersByCategoryScreen(),
      callAppointmentScreen: (context) => const CallAppointmentScreen(),
      chatAppointmentScreen: (context) =>  ChatAppointmentScreen(),
      appointmentHistoryScreen: (context) => const AppointmentHistoryScreen(),
      appointmentHistoryDetailScreen: (context) =>
          const AppointmentHistoryScreen(),
      walletScreen: (context) => const WalletScreen(),
      blogsScreen: (context) => const BlogsScreen(),
      blogDetailScreen: (context) => BlogDetailScreen(),
      eventsScreen: (context) => const EventsScreen(),
      eventDetailScreen: (context) => EventDetailScreen(),
      quickBuyServices: (context) => const QuickBuyServicesScreen(),
      // videoCallScreen: (context) => const JoinChannelVideo(),
      // audioCallScreen: (context) => const JoinChannelAudio(),
    };
  }
}
