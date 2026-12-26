import 'package:fuodz/constants/api.dart';

import '../config/app_configs.dart';

// final String baseUrl = GlobalConfiguration().get('base_url');
// final String apiBaseUrl = GlobalConfiguration().get('api_base_url');
// final String mediaUrl = GlobalConfiguration().get('media_url');
final String baseUrl = Api.webURL;
final String apiBaseUrl = Api.baseUrl + '/';
final String mediaUrl = Api.webURL;

/// Address of a picture: the server may send a path or a full address.
String mediaLink(Object? path) {
  final p = '${path ?? ''}';
  return p.startsWith('http') ? p : '$mediaUrl$p';
}

///---fcm
const String fcmService = 'https://fcm.googleapis.com/fcm/send';

///---auth
// String signUpWithEmailURL = apiBaseUrl + 'signup-email';
String signUpWithEmailURL = '${apiBaseUrl}lawyers/register';
String signInWithEmailURL = '${apiBaseUrl}auth/login';
String socialLoginURL = '${apiBaseUrl}auth/social_login';
String signOutURL = '${apiBaseUrl}auth/logout';

///---logged-in-user
String getLoggedInUserUrl = '${apiBaseUrl}auth/user';

String contactUsUrl = '${apiBaseUrl}contactus';

//---edit-or-update-profile
String editUserProfileURL = '${apiBaseUrl}customers/update_general_info';

///---consultant-profile-by-id
String getLawyerProfileUrl = '${apiBaseUrl}lawyers/';

///---featured 
String getFeaturedLawyers = '${apiBaseUrl}featured_lawyers';

///---all listings
String getAllLawyers = '${apiBaseUrl}filter_lawyers';
String getLawyersByCategory = '${apiBaseUrl}filter_lawyers?lawyer_category=';
String getAllBlogsPosts = '${apiBaseUrl}filter_posts'; 
String getAllLawFirms = '${apiBaseUrl}filter_law_firms';

///---categories
String getLawyerCategoriesURL = '${apiBaseUrl}lawyer_categories';
String getLawyerMainCategoriesURL =
    '${apiBaseUrl}lawyer_main_categories_with_childrens';

///---top-rated
String getTopRatedLawyers = '${apiBaseUrl}top_rated_lawyers';

///---book-appointment
String getScheduleAvailableDaysURL =
    '${apiBaseUrl}get-scheduled-available-days';
String getScheduleSlotsForMenteeUrl = '${apiBaseUrl}get-date-schedule';
String bookAppointmentUrl = '${apiBaseUrl}bookAppointment';

///---appointment-log-user
String getAppointmentsDetailURL = '${apiBaseUrl}appointmentDetails';

/// Blogs
String categoriesBlogUrl = '${apiBaseUrl}categoriesBlogs';
String blogCategoriesUrl = '${apiBaseUrl}blogCategories';
String createConsultantBlogUrl = '${apiBaseUrl}create_consultant_blog';
String consultantBlogUrl = '${apiBaseUrl}consultant_blogs';
String blogDetailUrl = '${apiBaseUrl}blogDetail';
String updateConsultantBlogUrl = '${apiBaseUrl}update_consultant_blog';
String deleteConsultantBlogUrl = '${apiBaseUrl}delete_consultant_blog';

///---lawyer-reviews
String getLawyerReviews = '${apiBaseUrl}filter_lawyer_reviews';

///---lawyer-podcasts
String getLawyerPodcasts = '${apiBaseUrl}filter_lawyer_podcasts';

///---lawyer-broadcasts
String getLawyerBroadcasts = '${apiBaseUrl}filter_lawyer_broadcasts';

///---lawyer-reviews
String getLawFirmReviews = '${apiBaseUrl}filter_law_firm_reviews';

///---agora
// String agoraTokenUrl = apiBaseUrl + 'agoraToken';
String agoraTokenUrl = '${apiBaseUrl}customers/api_generate_agora_token';

///---chat services
String getMessagesUrl = '${apiBaseUrl}customers/api_get_chat_messages/';
String sendMessageUrl = '${apiBaseUrl}customers/api_send_chat_message';

///---reset-password
String forgotPasswordUrl = '${apiBaseUrl}auth/forgot_password';
String newPasswordUrl = '${apiBaseUrl}reset-password';

/// All Settings
String getAllSettingUrl = '${apiBaseUrl}settings';

/// Get Terms and Conditions
String getTermsConditionsUrl = '${apiBaseUrl}terms_conditions';

// Get Lawyer Appointment Types
String getLawyerAppointmentTypes = '${apiBaseUrl}lawyers/profile/';

// Get Lawyer Book Appointment
String getLawyerBookAppointment = '${apiBaseUrl}lawyers/profile/';

// Customer Book Appointment
String customerBookAppointment = '${apiBaseUrl}customers/book_appointment';

// Stripe Payment API URL
String stripePaymentUrl = "https://api.stripe.com/v1/payment_intents";
String getAgoraTokenUrl = '${apiBaseUrl}lawyers/api_generate_agora_token';

// Get Customer Appointment History
String getCustomerAppointmentHistory =
    "${apiBaseUrl}customers/get_filter_appointment_logs";

// Generate Appointment Schedule Slots Lawyer
String generateAppointmentScheduleSlotsUrl =
    apiBaseUrl + 'lawyers/save_appointment_schedules';
// Content Pages URls
String contentPagesURL = "${apiBaseUrl}company_page";
String getAppointmentScheduleSlotsUrl =
    apiBaseUrl + 'lawyers/api_appointment_schedules';

// Get Lawyer Appointment History
String getLawyerAppointmentHistory =
    "${apiBaseUrl}lawyers/get_filter_appointment_logs";

// Update Appointment Status Code
String updateAppointmentStatusCodeURL =
    "${apiBaseUrl}lawyers/update_appointment_status/";

// Content Pages URls
