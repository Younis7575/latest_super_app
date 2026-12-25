import 'dart:math' as math;
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/consulting/models/lawyer_appointment_history_model.dart';
import 'package:fuodz/consulting/models/lawyer_model.dart';
import 'package:fuodz/spotify/model/pagesmodel.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/consulting/models/all_law_firms_model.dart';
import 'package:fuodz/consulting/models/customer_appointment_history_model.dart';
import '../../models/channel_event_model.dart';
import '../../models/generate_agoratoken_model.dart';
import '../../models/all_events_model.dart';
import '../../models/all_lawyers_model.dart';
import '../screens/agora_call/get_agora_token_model.dart';

class GeneralController extends GetxController {
  bool formLoaderController = false;
  var pagesmodel = PagesModel();
  var loading = false.obs;

  get appDescription => null;

  updateFormLoaderController(bool newValue) {
    formLoaderController = newValue;
    update();
  }

  bool callLoaderController = false;

  updateCallLoaderController(bool newValue) {
    callLoaderController = newValue;
    update();
  }

  String? appBarSelectedCountryCode = '+92';

  updateAppBarSelectedCountryCode(String? newValue) {
    appBarSelectedCountryCode = newValue;
    update();
  }

  focusOut(BuildContext context) {
    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus) {
      currentFocus.unfocus();
    }
  }

  User? currentUserModel;

  String chars =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  math.Random rnd = math.Random();

  String getRandomString(int length) => String.fromCharCodes(Iterable.generate(
      length, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));

  String? selectedChannel;

  updateSelectedChannel(String? newValue) {
    selectedChannel = newValue;
    update();
  }

  GenerateAgoraTokenModel generateAgoraTokenModel = GenerateAgoraTokenModel();

  ChannelEventModel channelEventModel = ChannelEventModel();

  int callerType = 2;

  updateCallerType(dynamic i) {
    callerType = i;
    update();
  }

  GetAgoraTokenModel getAgoraTokenModel = GetAgoraTokenModel();
  bool? goForCall = true;

  updateGoForCall(bool? newValue) {
    goForCall = newValue;
    update();
  }

  String? channelForCall;
  String? tokenForCall;

  updateTokenForCall(String? newValueToken) {
    tokenForCall = newValueToken;
    update();
  }

  updateChannelForCall(String? newValueChannel) {
    channelForCall = newValueChannel;
    update();
  }

  dynamic displayDateTime(dateandTime) {
    return DateFormat('dd.MM.yyyy HH:mm')
        .format(DateTime.parse(dateandTime).toLocal());
  }

  dynamic displayDate(date) {
    return DateFormat('dd.MM.yyyy').format(DateTime.parse(date).toLocal());
  }

  bool getPaginationProgressCheck = false;

  changeGetPaginationProgressCheck(bool value) {
    getPaginationProgressCheck = value;
    update();
  }

//-----------------------------selected lawyer for detail view
  LawyerModel selectedLawyerForView = LawyerModel();
  updateSelectedLawyerForView(
    LawyerModel newValue,
  ) {
    selectedLawyerForView = newValue;
    update();
  }

//-----------------------------selected Appointment History for detail view
  CustomerAppointmentHistoryModel selectedAppointmentHistoryForView =
      CustomerAppointmentHistoryModel();
  updateSelectedAppointmentHistoryForView(
    CustomerAppointmentHistoryModel newValue,
  ) {
    selectedAppointmentHistoryForView = newValue;
    update();
  }

  LawyerAppointmentHistoryModel selectedAppointmentHistoryLawyerForView =
      LawyerAppointmentHistoryModel();
  updateSelectedAppointmentLawyerHistoryForView(
    LawyerAppointmentHistoryModel newValue,
  ) {
    selectedAppointmentHistoryLawyerForView = newValue;
    update();
  }

  EventModel selectedEventForView = EventModel();
  updateSelectedEventForView(
    EventModel newValue,
  ) {
    selectedEventForView = newValue;
    update();
  }

  LawFirmModel selectedLawFirmForView = LawFirmModel();
  updateSelectedLawFirmForView(
    LawFirmModel newValue,
  ) {
    selectedLawFirmForView = newValue;
    update();
  }

  bool appointmentStatusLoaderController = false;

  updateAppointmentStatusLoaderController(bool newValue) {
    appointmentStatusLoaderController = newValue;
    update();
  }

  GetLoggedInLawyerDataModel?
      currentLawyerModel; //  for saving all-generic-app-data

  Map<String, dynamic>? appointmentObject;

  int? userIdForSendNotification;

  updateUserIdForSendNotification(int? newValue) {
    userIdForSendNotification = newValue;
    update();
  }

  int? appointmentIdForSendNotification;

  updateAppointmentIdForSendNotification(int? newValue) {
    appointmentIdForSendNotification = newValue;
  }

  getPages() {}
}
