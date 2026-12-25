import 'dart:convert';
import 'package:fuodz/fundraising/backend/model/dashbaord/dashboard_model.dart';
import '../model/donation/donation_history_model.dart';
import 'package:http/http.dart' as http;

import '../model/drawer/campaign_details_model.dart';
import '../model/drawer/event_details_model.dart';
import '../utils/api_method.dart';
import '../utils/custom_snackbar.dart';
import 'api_endpoint.dart';

class ApiServices {
  static Future<DashboardModel> dashbordApi() async {
    var mapResponse = await ApiMethod().get("${ApiEndpoint.dashboadURl}");
// log(mapResponse.toString());
    DashboardModel addMoneyInfoModel = DashboardModel.fromJson((mapResponse));

    return addMoneyInfoModel;
  }

  static Future<CampaignDetailsModel?> campaignDetailsAPi(String id) async {
    final apiResult =
        await http.get(Uri.parse("${ApiEndpoint.campaignDetailsURL}$id"));

    CampaignDetailsModel campaignDetailsModel =
        CampaignDetailsModel.fromJson(jsonDecode(apiResult.body));

    return campaignDetailsModel;
  }

  //event model method
  static Future eventsApi() async {
    try {
      var mapResponse = await ApiMethod().get("${ApiEndpoint.eventsURL}");

      if (mapResponse != null) {
        return mapResponse;
      }
    } catch (e) {
      CustomSnackBar.error('Something went Wrong! eventsModel api Info ');
      return null;
    }
    return null;
  }

  static Future<EventDetailsModel?> eventsDetailsApi(id, languageCode) async {
    final apiResult =
        await http.get(Uri.parse("${ApiEndpoint.eventsDetailsURL}$id"));
    print("Event api ${apiResult.body}");
    EventDetailsModel eventsDetailsModel =
        EventDetailsModel.fromJson(jsonDecode(apiResult.body));

    return eventsDetailsModel;
  }

  //

  /// The server's answer, or null when it refused (ApiMethod shows the reason).
  static Future donationBalacnceApi({required body}) =>
      ApiMethod().post(ApiEndpoint.donationSubmitURL, body);

//history
  static Future<DonationHistoryModel?> donateHistoryApi(id) async {
    final apiResult =
        await http.get(Uri.parse("${ApiEndpoint.donateHistoryURL}/$id"),
            headers: await ownServerAuth(ApiEndpoint.donateHistoryURL));

    DonationHistoryModel donationInfoModel =
        DonationHistoryModel.fromJson(jsonDecode(apiResult.body));

    return donationInfoModel;
  }
}
