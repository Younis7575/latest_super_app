import 'package:get/get.dart';
import 'package:fuodz/banking/views/screens/about/faq/faq_screen.dart';
import 'package:fuodz/banking/views/screens/account/change-password/change_password_screen.dart';
import 'package:fuodz/banking/views/screens/account/edit-profile/edit_profile_screen.dart';
import 'package:fuodz/banking/views/screens/deposits/deposit_webview/deposit_payment_webview.dart';
import 'package:fuodz/banking/views/screens/deposits/deposits_screen.dart';
import 'package:fuodz/banking/views/screens/deposits/new_deposit/new_deposit_screen.dart'; 
import 'package:fuodz/banking/views/screens/home/home_screen.dart'; 
import 'package:fuodz/banking/views/screens/notification/notification_screen.dart'; 
import 'package:fuodz/banking/views/screens/transaction/transaction_screen.dart';
import 'package:fuodz/banking/views/screens/transfer/my_bank_transfer_screen/my_bank_transfer_screen.dart';
import 'package:fuodz/banking/views/screens/transfer/transfer_screen/transfer_screen.dart';
import 'package:fuodz/banking/views/screens/withdraw/add_withdraw_screen/add_withdraw_method_screen.dart';
import 'package:fuodz/banking/views/screens/withdraw/confirm_withdraw_screen/withdraw_confirm_screen.dart';
import 'package:fuodz/banking/views/screens/withdraw/withdraw_history/withdraw_screen.dart';

import '../../views/screens/transfer/other_bank_transfer_screen/transfer_other_bank_screen.dart';
import '../../views/screens/transfer/transfer_history_screen/transfer_history_screen.dart';
import '../../views/screens/transfer/wire_transfer_screen/wire_transfer_screen.dart';

class RouteHelper {
  static const String splashScreen = "/splash";
  static const String forgotPasswordScreen = "/forgot_password_screen";
  static const String onBoardScreen = "/onboard";
  static const String loginScreen = "/login";
  static const String registrationScreen = "/registration";
  static const String homeScreen = "/home_screen";

  static const String emailVerificationScreen = '/verify_email';
  static const String smsVerificationScreen = '/verify_sms';
  static const String forgetPasswordScreen = '/forget_password';
  static const String verifyPassCodeScreen = '/verify_pass_code';
  static const String resetPasswordScreen = '/reset_pass';
  static const String twoFactorVerificationScreen = '/two_fa_screen';
  static const String privacyScreen = '/privacy_screen';

  //account
  static const String profileScreen = '/profile';
  static const String editProfileScreen = "/edit_profile";
  static const String profileCompleteScreen = '/profile_complete_screen';
  static const String changePasswordScreen = '/change_password';

  //notification
  static const String notificationScreen = '/notification_screen';

  static const String kycScreen = '/kyc_screen';
  static const String menuScreen = '/menu_screen';

  //refer screen
  static const String referralScreen = "/referral";

  //deposit
  static const String depositsScreen = "/deposits";
  static const String depositsDetailsScreen = "/deposits_details";
  static const String newDepositScreenScreen = "/deposits_money";
  static const String depositWebViewScreen = '/deposit_webView';

  //transfer
  static const String transferScreen = "/transfer";
  static const String wireTransferScreen = "/wire_transfer";
  static const String transferHistoryScreen = "/transfer-history";
  static const String myBankTransferScreen = "/viser_bank_transfer_icon";
  static const String otherBankTransferScreen = "/other_bank_transfer_screen";

  //withdraw
  static const String withdrawScreen = "/withdraw";
  static const String addWithdrawMethodScreen = "/withdraw_method";

  static const String withdrawOtpScreen = "/withdraw_otp";
  static const String withdrawConfirmScreenScreen = "/withdraw_preview_screen";

  static const String otpScreen = "/otp_screen";

  //fdr screen
  static const String fdrScreen = "/fdr_plan_screen";
  static const String fdrConfirmScreen = "/fdr_confirm_screen";
  static const String timerOtpScreen = "/timer_otp";
  static const String fdrDetailsScreen = "/fdr_details_screen";
  static const String fdrInstallmentLogScreen = "/fdr_installment_log_screen";

  //dps screen
  static const String dpsScreen = "/dps_screen";
  static const String dpsConfirmScreen = "/dps_confirm_screen";
  static const String dpsInstallmentLogScreen = "/dps_installment_log_screen";

  //load screen
  static const String loanScreen = "/loan_plan_screen";
  static const String loanConfirmScreen = "/loan_confirm_screen";
  static const String applyLoanScreen = "/apply_loan";
  static const String loanInstallmentLogScreen = "/loan_installment_log_screen";

  //transaction screen
  static const String transactionScreen = "/transaction";

  //privacy policy screen
  static const String termsServicesScreen = "/terms_services";
  static const String faqScreen = "/faq-screen";

  static List<GetPage> routes = [
    // GetPage(name: splashScreen, page: () => const SplashScreen()),
    // GetPage(
    //     name: forgotPasswordScreen, page: () => const ForgetPasswordScreen()),
    // GetPage(name: loginScreen, page: () => const LoginScreen()),
    // GetPage(name: registrationScreen, page: () => const RegistrationScreen()),
    GetPage(name: homeScreen, page: () => const BankingHomeScreen()),
    // GetPage(name: referralScreen, page: () => const ReferralScreen()),
    // GetPage(
    //     name: profileCompleteScreen, page: () => const ProfileCompleteScreen()),
    GetPage(name: depositsScreen, page: () => const DepositsScreen()),
    GetPage(name: newDepositScreenScreen, page: () => const NewDepositScreen()),
    GetPage(name: withdrawScreen, page: () => const WithdrawScreen()),
    GetPage(
        name: addWithdrawMethodScreen, page: () => const AddWithdrawMethod()),
    GetPage(
        name: withdrawConfirmScreenScreen,
        page: () => const WithdrawConfirmScreen()),
    GetPage(name: transferScreen, page: () => const TransferScreen()),
    GetPage(
        name: otherBankTransferScreen,
        page: () => const TransferOtherBankScreen()),
    GetPage(
        name: myBankTransferScreen, page: () => const MyBankTransferScreen()),
    GetPage(name: wireTransferScreen, page: () => const WireTransferScreen()),
    GetPage(
        name: transferHistoryScreen, page: () => const TransferHistoryScreen()),
    // GetPage(name: fdrScreen, page: () => const FDRScreen()),
    // GetPage(
    //     name: fdrInstallmentLogScreen,
    //     page: () => const FDRInstallmentLogScreen()),
    // GetPage(name: fdrConfirmScreen, page: () => const ConfirmFDRScreen()),
    // GetPage(name: dpsScreen, page: () => const DPSScreen()),
    // GetPage(
    //     name: dpsInstallmentLogScreen,
    //     page: () => const DPSInstallmentLogScreen()),
    // GetPage(name: dpsConfirmScreen, page: () => const ConfirmDPSScreen()),
    // GetPage(name: loanScreen, page: () => const LoanScreen()),
    // GetPage(name: loanConfirmScreen, page: () => const LoanConfirmScreen()),
    // GetPage(
    //     name: loanInstallmentLogScreen,
    //     page: () => const LoanInstallmentLogScreen()),
    GetPage(name: transactionScreen, page: () => const TransactionScreen()),
    GetPage(name: editProfileScreen, page: () => const EditProfileScreen()),
    GetPage(
        name: changePasswordScreen, page: () => const ChangePasswordScreen()),
    // GetPage(name: menuScreen, page: () => const MenuScreen()),
    // GetPage(name: profileScreen, page: () => const MyProfileScreen()),
    // GetPage(name: termsServicesScreen, page: () => const PrivacyScreen()),
    GetPage(name: notificationScreen, page: () => const NotificationScreen()),
    GetPage(
        name: depositWebViewScreen,
        page: () => WebViewExample(redirectUrl: Get.arguments)),
    GetPage(name: faqScreen, page: () => const FaqScreen()),
    // GetPage(name: privacyScreen, page: () => const PrivacyScreen()),
    // GetPage(name: kycScreen, page: () => const KycScreen()),
    // GetPage(name: otpScreen, page: () => const OtpScreen()),
    // GetPage(
    //     name: twoFactorVerificationScreen,
    //     page: () => TwoFactorVerificationScreen(
    //         isProfileCompleteEnable: Get.arguments)),
  ];
}
