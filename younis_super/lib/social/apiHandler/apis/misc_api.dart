import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/social/apiHandler/api_wrapper.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';
import 'package:fuodz/social/helper/imports/models.dart';

import '../../model/follow_request.dart';
import '../../model/support_request_response.dart';

class MiscApi {
  static getProfileCategoryType(
      {required Function(List<CategoryModel>) resultCallback}) {
    var url = NetworkConstantsUtil.profileCategoryTypes;

    Get.snackbar('', loadingString.tr);
    ApiWrapper().getApi(url: url).then((result) {
      Get.back();
      if (result?.success == true) {
        var items = result!.data['profileCategoryType'];
        resultCallback(List<CategoryModel>.from(
            Safe.list(items).map((x) => CategoryModel.fromJson(x))));
      }
    });
  }

  static getPolls({required Function(List<PollsModel>) resultCallback}) async {
    var url = NetworkConstantsUtil.getPolls;

    await ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        var items = result!.data['poll']['items'];
        resultCallback(
            List<PollsModel>.from(Safe.list(items).map((x) => PollsModel.fromJson(x))));
      }
    });
  }

  static postPollAnswer(
      {required int pollId,
      // required int pollQuestionId,
      required int questionOptionId,
      required Function(List<PollsModel>) resultCallback}) async {
    var url = NetworkConstantsUtil.postPoll;

    await ApiWrapper().postApi(url: url, param: {
      "poll_id": pollId.toString(),
      // "poll_question_id": pollQuestionId.toString(),
      "question_option_id": questionOptionId.toString(),
    }).then((response) {
      if (response?.success == true) {
        var result = response!.data['result'];
        var question = result['question'].first;
        question['pollQuestionOption'] = result['questionOption'];

        resultCallback(List<PollsModel>.from(
            [question].map((x) => PollsModel.fromJson(x))));
      }
    });
  }

  static getNotifications(
      {required Function(List<NotificationModel>, APIMetaData)
          resultCallback}) async {
    var url = NetworkConstantsUtil.getNotifications;

    ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        var items = result!.data['notification']['items'];
        resultCallback(
            List<NotificationModel>.from(
                Safe.list(items).map((x) => NotificationModel.fromJson(x))),
            APIMetaData.fromJson(Safe.map(result.data['notification']['_meta'])));
      }
    });
  }

  static updateNotificationSettings(
      {required String likesNotificationStatus,
      required String commentNotificationStatus,
      required VoidCallback resultCallback}) async {
    var url = NetworkConstantsUtil.notificationSettings;
    ApiWrapper().postApi(url: url, param: {
      "like_push_notification_status": likesNotificationStatus,
      "comment_push_notification_status": commentNotificationStatus
    }).then((result) {
      if (result?.success == true) {}
    });
  }

  static getSettings({required Function(SettingModel) resultCallback}) async {
    var url = NetworkConstantsUtil.getSettings;

    ApiWrapper().getApiWithoutToken(url: url).then((result) {
      if (result?.success == true) {
        var setting = result!.data['setting'];
        resultCallback(SettingModel.fromJson(setting));
      }
    });
  }

  static sendSupportRequest(
      {required String name,
      required String email,
      required String phone,
      required String message}) async {
    var url = NetworkConstantsUtil.submitRequest;
    dynamic param = {
      "name": name,
      "email": email,
      "phone": phone,
      "request_message": message
    };
    ApiWrapper().postApi(url: url, param: param).then((result) {
      if (result?.success == true) {}
    });
  }

  static getSupportMessages(
      {required Function(List<SupportRequest>, APIMetaData)
          resultCallback}) async {
    var url = NetworkConstantsUtil.supportRequests;

    ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        List items = Safe.list(result!.data['supportRequest']['items']);
        resultCallback(items.map((e) => SupportRequest.fromJson(e)).toList(),
            APIMetaData.fromJson(Safe.map(result.data['supportRequest']['_meta'])));
      }
    });
  }

  static getSupportMessageView(int id) async {
    var url =
        NetworkConstantsUtil.supportRequestView.replaceAll('id', id.toString());

    ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {}
    });
  }

  static searchHashtag(
      {required String hashtag,
      required int page,
      required Function(List<Hashtag>, APIMetaData) resultCallback}) async {
    var url = '${NetworkConstantsUtil.searchHashtag}$hashtag&page=$page';

    ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        var items = result!.data['results']['items'];
        resultCallback(
            List<Hashtag>.from(Safe.list(items).map((x) => Hashtag.fromJson(x))),
            APIMetaData.fromJson(Safe.map(result.data['results']['_meta'])));
      }
    });
  }

  static getFAQ({required Function(List<FAQModel>) resultCallback}) async {
    var url = NetworkConstantsUtil.getFAQs;

    ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        var items = result!.data['faq']['items'];

        resultCallback(
            List<FAQModel>.from(Safe.list(items).map((x) => FAQModel.fromJson(x))));
      }
    });
  }

  static Future uploadFile(String filePath,
      {required UploadMediaType type,
      required GalleryMediaType mediaType,
      required Function(String, String) resultCallback}) async {
    Get.snackbar('', loadingString.tr);

    await ApiWrapper()
        .uploadFile(
            url: NetworkConstantsUtil.uploadFileImage,
            file: filePath,
            mediaType: mediaType,
            type: type)
        .then((result) {
      Get.back();
      if (result?.success == true) {
        var items = Safe.list(result!.data['files']);

        resultCallback(Safe.str(items.first['file']), Safe.str(items.first['fileUrl']));
      }
    });
  }

  static getFollowRequests(
      {required int page,
      required Function(List<FollowRequestModel>, APIMetaData)
          resultCallback}) async {
    var url = '${NetworkConstantsUtil.followRequests}&page=$page';

    await ApiWrapper().getApi(url: url).then((result) {
      if (result?.success == true) {
        var items = result!.data['followingRequest']['items'];
        resultCallback(
            List<FollowRequestModel>.from(
                Safe.list(items).map((x) => FollowRequestModel.fromJson(x))),
            APIMetaData.fromJson(Safe.map(result.data['followingRequest']['_meta'])));
      }
    });
  }

  static acceptFollowRequest({required int userId}) async {
    var url = NetworkConstantsUtil.acceptFollowRequestString;

    await ApiWrapper().postApi(
        url: url, param: {"user_id": userId.toString()}).then((result) {});
  }

  static declineFollowRequest({required int userId}) async {
    var url = NetworkConstantsUtil.declineFollowRequestString;

    await ApiWrapper().postApi(
        url: url, param: {"user_id": userId.toString()}).then((result) {});
  }
}
