// ignore_for_file: nullable_type_in_catch_clause

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:fuodz/E-School/utils/constants.dart';
import 'package:fuodz/E-School/utils/errorMessageKeysAndCodes.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart'
    show ownServerAuth;

class ApiException implements Exception {
  String errorMessage;

  ApiException(this.errorMessage);

  @override
  String toString() {
    return errorMessage;
  }
}

/// The super app's sign-in is not valid any more.
class SignedOutException extends ApiException {
  SignedOutException() : super("Please sign in again");
}

// ignore: avoid_classes_with_only_static_members
class Api {
  // Student app APIs
  static String studentLogin = "${databaseUrl}student/login";
  static String studentProfile = "${databaseUrl}student/get-profile-data";
  static String studentSubjects = "${databaseUrl}student/subjects";
  // get subjects of given class
  static String classSubjects = "${databaseUrl}student/class-subjects";
  static String studentTimeTable = "${databaseUrl}student/timetable";
  static String studentExamList = "${databaseUrl}student/get-exam-list";
  static String studentExamDetails = "${databaseUrl}student/get-exam-details";
  static String selectStudentElectiveSubjects =
      "${databaseUrl}student/select-subjects";
  static String getLessonsOfSubject = "${databaseUrl}student/lessons";
  static String getstudyMaterialsOfTopic =
      "${databaseUrl}student/lesson-topics";
  static String getStudentAttendance = "${databaseUrl}student/attendance";
  static String getAssignments = "${databaseUrl}student/assignments";
  static String submitAssignment = "${databaseUrl}student/submit-assignment";
  static String generalAnnouncements = "${databaseUrl}student/announcements";
  static String parentDetailsOfStudent = "${databaseUrl}student/parent-details";
  static String deleteAssignment =
      "${databaseUrl}student/delete-assignment-submission";
  static String studentResults = "${databaseUrl}student/exam-marks";
  static String requestResetPassword = "${databaseUrl}student/forgot-password";
  static String studentExamOnlineList =
      "${databaseUrl}student/get-online-exam-list";
  static String studentExamOnlineQuestions =
      "${databaseUrl}student/get-online-exam-questions";
  static String studentSubmitOnlineExamAnswers =
      "${databaseUrl}student/submit-online-exam-answers";
  static String studentOnlineExamResultList =
      "${databaseUrl}student/get-online-exam-result-list";
  static String studentOnlineExamResult =
      "${databaseUrl}student/get-online-exam-result";
  static String studentOnlineExamReport =
      "${databaseUrl}student/get-online-exam-report";
  static String studentAssignmentReport =
      "${databaseUrl}student/get-assignments-report";

  // APIs that will be used in both student and parent app
  static String getSliders = "${databaseUrl}sliders";
  static String logout = "${databaseUrl}logout";
  static String settings = "${databaseUrl}settings";
  static String holidays = "${databaseUrl}holidays";
  static String changePassword = "${databaseUrl}change-password";

  // Parent app APIs
  static String subjectsByChildId = "${databaseUrl}parent/subjects";
  static String parentLogin = "${databaseUrl}parent/login";
  static String parentProfile = "${databaseUrl}parent/get-profile-data";
  static String lessonsOfSubjectParent = "${databaseUrl}parent/lessons";
  static String getstudyMaterialsOfTopicParent =
      "${databaseUrl}parent/lesson-topics";
  static String getAssignmentsParent = "${databaseUrl}parent/assignments";
  static String getStudentAttendanceParent = "${databaseUrl}parent/attendance";
  static String getStudentTimetableParent = "${databaseUrl}parent/timetable";
  static String getStudentExamListParent = "${databaseUrl}parent/get-exam-list";
  static String getStudentResultsParent = "${databaseUrl}parent/exam-marks";
  static String getStudentExamDetailsParent =
      "${databaseUrl}parent/get-exam-details";
  static String generalAnnouncementsParent =
      "${databaseUrl}parent/announcements";
  static String getStudentTeachersParent = "${databaseUrl}parent/teachers";
  static String forgotPassword = "${databaseUrl}forgot-password";
  static String getStudentFeesDetailParent =
      "${databaseUrl}parent/fees-details";
  static String addFeesTransaction =
      "${databaseUrl}parent/add-fees-transaction";
  static String failPaymentTransaction =
      "${databaseUrl}parent/fail-payment-transaction";
  static String storeFeesParent = "${databaseUrl}parent/store-fees";
  static String getPaidFeesListParent = "${databaseUrl}parent/fees-paid-list";
  static String downloadFeesPaidReceiptParent =
      "${databaseUrl}parent/fees-paid-receipt-pdf";
  static String parentExamOnlineList =
      "${databaseUrl}parent/get-online-exam-list";
  static String parentOnlineExamResultList =
      "${databaseUrl}parent/get-online-exam-result-list";
  static String parentOnlineExamResult =
      "${databaseUrl}parent/get-online-exam-result";
  static String parentOnlineExamReport =
      "${databaseUrl}parent/get-online-exam-report";
  static String parentAssignmentReport =
      "${databaseUrl}parent/get-assignments-report";
  static String getFeesTransactions =
      "${databaseUrl}parent/fees-transactions-list";

  /// The super app's own sign-in; [ownServerAuth] gives it to our server only.
  static Future<Options> _options(String url) async =>
      Options(headers: await ownServerAuth(url));

  static Future<Map<String, dynamic>> _read(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final data = (await request()).data;
      if (data['error']) {
        throw ApiException(_message(data) ?? data['code'].toString());
      }
      return Map.from(data);
    } on DioError catch (e) {
      if (e.response?.statusCode == 503 || e.response?.statusCode == 500) {
        throw ApiException(ErrorMessageKeysAndCode.internetServerErrorCode);
      }
      if (e.response?.statusCode == 401) {
        throw SignedOutException();
      }
      throw ApiException(
        e.error is SocketException
            ? ErrorMessageKeysAndCode.noInternetCode
            : _message(e.response?.data) ??
                ErrorMessageKeysAndCode.defaultErrorMessageCode,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(ErrorMessageKeysAndCode.defaultErrorMessageCode);
    }
  }

  /// What the server says in words, if it says something.
  static String? _message(dynamic data) {
    final message = data is Map ? data['message'] : null;
    return message is String && message.contains(' ') ? message : null;
  }

  static Future<Map<String, dynamic>> post({
    required Map<String, dynamic> body,
    required String url,
    required bool useAuthToken,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Function(int, int)? onSendProgress,
    Function(int, int)? onReceiveProgress,
  }) {
    final hasFiles = body.values
        .any((value) => value is List && value.any((e) => e is MultipartFile));
    return _read(
      () async => Dio().post(
        url,
        data: hasFiles
            ? FormData.fromMap(body, ListFormat.multiCompatible)
            : body,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
        onSendProgress: onSendProgress,
        options: await _options(url),
      ),
    );
  }

  static Future<Map<String, dynamic>> get({
    required String url,
    required bool useAuthToken,
    Map<String, dynamic>? queryParameters,
  }) {
    return _read(
      () async => Dio().get(
        url,
        queryParameters: queryParameters,
        options: await _options(url),
      ),
    );
  }

  static Future<void> download({
    required String url,
    required CancelToken cancelToken,
    required String savePath,
    required Function updateDownloadedPercentage,
  }) async {
    try {
      await Dio().download(
        url,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          // The size is not always known.
          if (total > 0) {
            updateDownloadedPercentage(received / total * 100);
          }
        },
        options: await _options(url),
      );
    } on DioError catch (e) {
      throw ApiException(
        e.error is SocketException
            ? ErrorMessageKeysAndCode.noInternetCode
            : ErrorMessageKeysAndCode.fileNotFoundErrorCode,
      );
    } catch (e) {
      throw ApiException(ErrorMessageKeysAndCode.defaultErrorMessageCode);
    }
  }
}
