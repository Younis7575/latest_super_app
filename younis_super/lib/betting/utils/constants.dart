import 'package:fuodz/constants/api.dart';

class Constants {
  static String baseUrl = Api.baseUrl;
  static String homeApiUrl = '$baseUrl/index';
  static String newsApiUrl = '$baseUrl/news';
  static String profileApiUrl = '$baseUrl/profile-setting';
  static String predictionApiUrl = '$baseUrl/prediction';
  static String gatewayApiUrl = '$baseUrl/deposit';
  static String depositApiUrl = '$baseUrl/deposit-callback';
  static String depositLogApiUrl = '$baseUrl/deposit-log';
  static String transactionLogApiUrl = '$baseUrl/transaction-log';
  static String betLogApiUrl = '$baseUrl/bet-log';
  static String withdrawMethodApiUrl = '$baseUrl/withdraw';
  static String withdrawPostApiUrl = '$baseUrl/withdraw/confirm';
  static String changePasswordApiUrl = '$baseUrl/password';
  static String updateProfileApiUrl = '$baseUrl/profile-setting';
  static String categoryMatchApiUrl = '$baseUrl/category/';
}
