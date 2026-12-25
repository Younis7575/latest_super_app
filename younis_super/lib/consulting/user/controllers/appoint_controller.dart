import 'package:flutter/material.dart';
import 'package:fuodz/consulting/api_services/get_service.dart';
import 'package:fuodz/consulting/api_services/post_service.dart';
import 'package:fuodz/consulting/api_services/urls.dart';
import 'package:fuodz/consulting/models/lawyer_appointment_schedule_model.dart';
import 'package:fuodz/consulting/models/lawyer_appointment_types_model.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import 'package:fuodz/consulting/user/controllers/lawyer_appointment_types_controller.dart';
import 'package:fuodz/consulting/user/controllers/lawyer_book_appointment_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ChatAppointmentController extends GetxController {
  var screenTitle = Get.parameters["screenTitle"];
  RxString formattedDate = RxString(DateFormat.yMd().format(DateTime.now()));
  RxString values = 'no'.obs;
  RxInt indexPage = 0.obs;
  Rx<DateTime> selectedDate = Rx<DateTime>(DateTime.now());
  RxString dayToday = RxString(DateFormat('EEEE').format(DateTime.now()));

  final typeId = 0.obs;
  final slotId = 0.obs;
  final loading = false.obs;
  final booking = false.obs;
  final schedule = Rxn<Schedule>();

  /// The kinds of appointment this lawyer offers: video call, audio call, chat.
  List<GetLawyerAppointmentTypesDataModel> get types =>
      Get.find<LawyerAppointmentTypesController>()
          .getLawyerAppointmentTypesModel
          .data ??
      [];

  /// A chat has no time of its own (type 3 on the server).
  bool get needsTime => typeId.value != 3;

  ScheduleSlots? get slot => schedule.value?.scheduleSlots
      ?.firstWhereOrNull((s) => s.id?.toInt() == slotId.value);

  TextEditingController get question =>
      Get.find<LawyerAppointmentScheduleController>()
          .liveChatQuestionFieldController;

  String get _date => DateFormat('yyyy-MM-dd').format(selectedDate.value);

  @override
  void onInit() {
    super.onInit();
    if (types.isNotEmpty) typeId.value = types.first.id?.toInt() ?? 0;
    loadTimes();
  }

  void chooseDate(DateTime day) {
    selectedDate.value = day;
    formattedDate.value = DateFormat.yMd().format(day);
    dayToday.value = DateFormat('EEEE').format(day);
    loadTimes();
  }

  void chooseType(int id) {
    typeId.value = id;
    loadTimes();
  }

  Future<void> loadTimes() async {
    final asked = '${typeId.value} $_date';
    slotId.value = 0;
    schedule.value = null;
    loading.value = true;
    await getMethod(
        Get.context!,
        '$getLawyerBookAppointment${Get.find<GeneralController>().selectedLawyerForView.userName}/book_appointment',
        {"appointment_type_id": typeId.value, "date": _date},
        false, (BuildContext context, bool ok, dynamic response) {
      // An answer for a day that is no longer chosen is left out.
      if (ok && asked == '${typeId.value} $_date') {
        schedule.value =
            GetLawyerAppointmentScheduleModel.fromJson(response).data?.schedule;
      }
    });
    if (asked == '${typeId.value} $_date') loading.value = false;
  }

  void next() {
    if (indexPage.value == 0 && question.text.trim().isEmpty) {
      return _say('Please write your question');
    }
    if (indexPage.value == 1 &&
        (schedule.value == null || (needsTime && slot == null))) {
      return _say(needsTime
          ? 'Please choose a time'
          : 'This lawyer is not available for this');
    }
    indexPage.value++;
  }

  /// The server takes the fee from the wallet and keeps the time.
  Future<void> book() async {
    if (booking.value) return;
    booking.value = true;
    try {
      await postMethod(
          Get.context!,
          customerBookAppointment,
          {
            "lawyer_id": Get.find<GeneralController>().selectedLawyerForView.id,
            "appointment_type_id": typeId.value,
            "question": question.text.trim(),
            "date": _date,
            if (needsTime) "appointment_schedule_id": slotId.value,
          },
          true, (BuildContext context, bool ok, dynamic response) {
        if (ok) {
          question.clear();
          indexPage.value = 3;
        } else {
          _say(response is Map && response['message'] != null
              ? '${response['message']}'
              : 'Please try again');
        }
      });
    } catch (_) {
      _say('Please try again');
    } finally {
      booking.value = false;
    }
  }

  void _say(String text) => Get.snackbar('Consulting', text,
      colorText: Colors.white, backgroundColor: Colors.black87);
}
