import 'package:fuodz/constants/api.dart';

class ConstRes {
  // Backend Config
}

// Backend Settings
String baseUrl = Api.baseUrl;
String itemBaseUrl = '${Api.webURL}/storage/';

// App Name
const String appName = 'VideoJet';

// Authentication Config
// 0 == Google, 1 == Apple, 2 == Email
const String loginType = '2';

// Pagination limit
const int cLimit = 15;

// Supporting email
const String cSupportEmail = 'help.videojet@gmaill.com';

// Branch Io Message
const String cCheckOut = 'Check this 👉';

// Revenue Cat
const revenueCatErrorEmail = 'https://errors.rev.cat/configuring-sdk';

// video Player skip video count
const skipVideoCount = 10;

// Series poster watch now always first season first episode show
const seriesStartingNumber = 'S1 E1';

// Home page Featured auto slider second
const featuredAutoSliderSecond = 5;
