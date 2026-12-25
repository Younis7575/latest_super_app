import 'package:fuodz/constants/api.dart';

class Config {

  static String baseUrl = '${Api.baseUrl}/';
  static String imgUrl = '${Api.webURL}/';
  static String pGateway = '${Api.webURL}/';

  static String signup = "reg_user.php";
  static String login = "user_login.php";
  static String mobileCheck = "mobile_check.php";
  static String forgotPassword = "forget_password.php";
  static String city = "citylist.php";
  static String homeData = "home_data.php";
  static String carType = "car-types";
  static String editProfile = "profile_edit.php";
  static String carBrand = "car-brands";
  static String policy = "pagelist.php";
  static String faq = "faq.php";
  static String payment = "paymentgateway.php";
  static String coupon = "u_couponlist.php";
  static String cCheck = "u_check_coupon.php";
  static String cInfo = "car_info.php";
  static String uFav = "user/{userId}/favorites";
  static String uFavCar = "get-favourite-cars";
  static String brandWise = "brandwisecar.php";
  static String typeWise = "typewisecar.php";

  // Book
  static String bookNow = "bike/rent";
  static String bookRange = "book_range.php";
  static String bookDetail = "get-car-booking-details";
  static String bookHistory = "book_history.php";

  // Wallet
  static String walletUp = "wallet_up.php";
  static String walletReport = "wallet_report.php";

  // View All
  static String viewFeature = "view_all_feature.php";
  static String viewPopular = "view_all_popular.php";

  static String pickUp = "pickup.php";
  static String rate = "u_rate_update.php";
  static String drop = "drop.php";
  static String rateList = "ratelist.php";
  static String cancel = "cancel.php";
  static String proImage = "pro_image.php";
  static String explore = "citywisecar.php";

  static String facilityList = "facilitylist.php";
  static String addCar = "rental/add-bike";
  static String updateCar = "updateBike/{id}";
  static String carList = "get-car-list";

  // Car Gallery
  static String addGallery = "upload-car-gallery";
  static String galleryList = "gallery_list.php";
  static String editGallery = "edit_gallery.php";

  // My booking Api
  static String myBookHistory = "bike/rentedbyme/{id}";
  static String myBookDetails = "my_book_details.php";
  static String completeBook = "complete_book.php";

  static String dashboard = "u_dashboard.php";
  static String requestWithdraw = 'request_withdraw.php';
  static String payoutList = "payout_list.php";
  static String otpVerify= "otp_verify.php";
  static String notificationList= "u_notification_list.php";

  static String accountDelete = "acc_delete.php";
  static String raferData = "referdata.php";

  static String payStack = "paystack/index.php";

  static const String smsType = 'sms_type.php';
  static const String msgOtp = 'msg_otp.php';
  static const String twilioOtp = 'twilio_otp.php';



  //bike/rentedbyme/{id}
  //bike/favoriteOrRemove
}


