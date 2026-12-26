import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/feesSettings.dart';
import 'package:fuodz/E-School/data/models/sessionYear.dart';

class AppConfiguration {
  AppConfiguration({
    required this.appLink,
    required this.iosAppLink,
    required this.appVersion,
    required this.iosAppVersion,
    required this.forceAppUpdate,
    required this.appMaintenance,
  });
  late final String appLink;
  late final String iosAppLink;
  late final String appVersion;
  late final String iosAppVersion;
  late final String forceAppUpdate;
  late final String appMaintenance;
  late final SessionYear sessionYear;
  late final String schoolName;
  late final String schoolTagline;
  late final FeesSettings feesSettings;
  late final String onlineExamRules;
  late final String isOnlineFeesPaymentEnabled;

  AppConfiguration.fromJson(Map<String, dynamic> json) {
    appLink = Safe.str(json['app_link'] ?? "");
    iosAppLink = Safe.str(json['ios_app_link'] ?? "");
    appVersion = Safe.str(json['app_version'] ?? "");
    iosAppVersion = Safe.str(json['ios_app_version'] ?? "");
    forceAppUpdate = Safe.str(json['force_app_update'] ?? "0");
    appMaintenance = Safe.str(json['app_maintenance'] ?? "0");
    schoolName = Safe.str(json['school_name'] ?? "");
    schoolTagline = Safe.str(json['school_tagline'] ?? "");
    sessionYear = SessionYear.fromJson(Safe.map(json['session_year'] ?? {}));
    feesSettings = FeesSettings.fromJson(Safe.map(json['fees_settings'] ?? {}));
    onlineExamRules = Safe.str(json['online_exam_terms_condition'] ?? "");
    isOnlineFeesPaymentEnabled = Safe.str(json['online_payment'] ?? "false");
  }
}
