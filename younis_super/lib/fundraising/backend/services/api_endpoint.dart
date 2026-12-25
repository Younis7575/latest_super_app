import 'package:fuodz/fundraising/extensions/custom_extensions.dart';
import 'package:fuodz/constants/api.dart';

class ApiEndpoint {
  static String baseUrl = Api.baseUrl;
//dashbaord url
  static String dashboadURl = '/dashboard'.addBaseURl();

//!drawer
  static String campaignURL = '/campaigns'.addBaseURl();
  static String campaignDetailsURL = '/campaign/details?id='.addBaseURl();
  static String eventsURL = '/events'.addBaseURl();
  static String eventsDetailsURL = '/event/details?id='.addBaseURl();
  static String languageURL = '/languages'.addBaseURl();
//!add_money

  static String addMoneyURL = '/add-money/information'.addBaseURl();
  static String addMoneySubmitURL = '/add-money/submit-data'.addBaseURl();
  static String stripeConfirmedURL =
      '/add-money/stripe/payment/confirm'.addBaseURl();
  static String addMoneyManualConfirmedURL =
      '/add-money/manual/payment/confirmed'.addBaseURl();

//! donation
  static String donationInfoURL = '/campaign/donation/gateway'.addBaseURl();
  static String donationSubmitURL = '/campaign/donation/submit'.addBaseURl();
  static String stripeDonationConfirmedURL =
      '/stripe/donation/confirm'.addBaseURl();
  static String donationManualConfirmedURL =
      '/manual/donation/confirmed'.addBaseURl();
//! donation  history
  static String donateHistoryURL = '/campaign/donation/history'.addBaseURl();
}
