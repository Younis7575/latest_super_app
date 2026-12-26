import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/ui_data/super_look.dart';
import 'dart:convert';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/holiday_model.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:http/http.dart' as http;

import '../../../../constants/app_text_styles.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;
 
class AddUpdateHoliday extends StatefulWidget {
  int? holidayId;
  DateTime? startDate;
  DateTime? endDate;
  String? description;
  AddUpdateHoliday(
      {this.holidayId = 0, this.startDate, this.endDate, this.description});

  @override
  _AddUpdateHolidayState createState() => _AddUpdateHolidayState();
}

class _AddUpdateHolidayState extends State<AddUpdateHoliday> {
  final kToday = DateTime.now();
  var kFirstDay;
  var kLastDay;
  List<dynamic> Function(DateTime)? events;
  DateRangePickerController controller = DateRangePickerController();
  TextEditingController descController = TextEditingController();
  Data? data;
  String? doctorId;
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    SharedPreferences.getInstance().then((pref) {
      setState(() {
        doctorId = pref.getString("userId");
      });
    });

    if (widget.startDate != null) {
      controller.selectedRange =
          PickerDateRange(widget.startDate, widget.endDate);
      descController.text = widget.description!;
    }

    kFirstDay = DateTime(kToday.year, kToday.month - 3, kToday.day);
    kLastDay = DateTime(kToday.year, kToday.month + 3, kToday.day);

    super.initState();
  }

  // List<Event> _getEventsForDay(DateTime day) {
  //   return events[day] ?? [];
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            header(),
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 20,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Select Date',
                          style: AppTextStyle.head1TextStyle(context),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Select a date or a number of dates for adding then to your holidays list',
                          style: AppTextStyle.head2TextStyle(context),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.all(16),
                        height: 300,
                        decoration: BoxDecoration(

                          border:
                              Border.all(color: Colors.grey.withOpacity(0.8)),
                        ),
                        child: SfDateRangePicker(
                          controller: controller,
                          enablePastDates: false,
                          maxDate: DateTime.now().add(Duration(days: 30)),
                          view: DateRangePickerView.month,
                          selectionMode: DateRangePickerSelectionMode.range,
                          onSelectionChanged: _onSelectionChanged,
                          initialSelectedRange: controller.selectedRange,
                          rangeSelectionColor: SuperLook.raised,
                          todayHighlightColor: SuperLook.green,
                          backgroundColor: PaintColor.bgColor,
                          startRangeSelectionColor: SuperLook.green,
                          endRangeSelectionColor: SuperLook.green,
                          rangeTextStyle: TextStyle(color: Colors.white),
                          headerStyle: DateRangePickerHeaderStyle(
                            backgroundColor: PaintColor.bgColor,
                            textStyle: TextStyle(color: Colors.white),
                          ),
                          monthViewSettings: DateRangePickerMonthViewSettings(
                            viewHeaderStyle: DateRangePickerViewHeaderStyle(
                              textStyle: TextStyle(color: Colors.white70),
                            ),
                          ),
                          monthCellStyle: DateRangePickerMonthCellStyle(
                            textStyle: TextStyle(color: Colors.white),
                            todayTextStyle: TextStyle(color: SuperLook.green),
                            disabledDatesTextStyle:
                                TextStyle(color: Colors.white30),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: CustomPaint( 
      painter: CustomSuperForm(),
                          child: TextFormField(
                            controller: descController,
                            validator: (val) {
                              if (val!.isEmpty) {
                                print(val);
                                return THIS_FIELD_IS_REQUIRED;
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              labelText: DESCRIPTION,
                              labelStyle: TextStyle(color: Colors.white),
                              border:InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            ),
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 40,
                      ),
                      Visibility(
                          visible: widget.holidayId != 0,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Center(child: removeButton()),
                              SizedBox(
                                height: 15,
                              ),
                            ],
                          )),
                      Center(child: addButton()),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

    );
  }

  Widget header() {
    return Stack(
      children: [
       
        Container(
          height: 60,
          color: PaintColor.appBarColor,
          child: Row(
            children: [
              SizedBox(
                width: 15,
              ),
              InkWell(
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.arrow_back, color: Colors.white),
              ),
              SizedBox(
                width: 10,
              ),
              Text(
                ADD_HOLIDAY,
                style:TextStyle(color: Colors.white),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget addButton() {
    return SuperButton(
      
      title: widget.holidayId == 0 ? ADD_HOLIDAY : UPDATE_HOLIDAY,
      onPressed: () {
          addHoliday();
        }, 
        
    );
  }

  Widget removeButton() {
    return SuperButton(
      
      title:  REMOVE,
      onPressed: () {
          removeHoliday();
        }, 
    );
  }

  removeHoliday() async {
    dialog();
    var request = http.Request('GET',
        Uri.parse('$SERVER_ADDRESS/deleteholiday?id=${widget.holidayId}'));

    request.headers.addAll(await ownServerAuth('$SERVER_ADDRESS/deleteholiday?id=${widget.holidayId}'));
    http.StreamedResponse response = await request.send();

    Navigator.pop(context);

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(await response.stream.bytesToString());
      if (jsonResponse['success'].toString() == '1') {
        Navigator.pop(context, true);
      } else {
        errorDialog(ERROR, Safe.str(jsonResponse['msg']));
      }
    } else {
      errorDialog(ERROR, response.reasonPhrase!);
    }
  }

  _onSelectionChanged(DateRangePickerSelectionChangedArgs data) {
    print(data.value);
  }

  addHoliday() async {
    if (controller.selectedRange == null) {
      errorDialog(ERROR, ADD_DATE_ERROR);
    } else if (formKey.currentState!.validate()) {
      print(controller.selectedRange!.startDate.toString().substring(0, 10));

      dialog();
      var request = http.MultipartRequest(
          'POST', Uri.parse('$SERVER_ADDRESS/saveholiday'));
      request.fields.addAll({
        'doctor_id': '$doctorId',
        'id': widget.holidayId.toString(),
        'start_date':
            controller.selectedRange!.startDate.toString().substring(0, 10),
        'end_date': controller.selectedRange!.endDate == null
            ? controller.selectedRange!.startDate.toString().substring(0, 10)
            : controller.selectedRange!.endDate.toString().substring(0, 10),
        'description': descController.text
      });

      request.headers.addAll(await ownServerAuth('$SERVER_ADDRESS/saveholiday'));
      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(await response.stream.bytesToString());
        print(jsonResponse);
        Navigator.pop(context);

        if (jsonResponse['success'].toString() == "1") {
          data = Data.fromJson(jsonResponse);
          Navigator.pop(context, true);
          print(data);
        } else {
          errorDialog(ERROR, Safe.str(jsonResponse['msg']));
        }
      } else {
        errorDialog(ERROR, response.reasonPhrase!);
        print(response.reasonPhrase);
      }
    }
  }

  errorDialog(String s1, String s2) {
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(
              s1,
              style: GoogleFonts.comfortaa(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s2,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                )
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: TextButton.styleFrom(
                  backgroundColor: AppColor.primaryColor,
                ),
                // color: Theme.of(context).primaryColor,
                child: Text(
                  OK,
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500, 
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          );
        });
  }

  dialog() {
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(
              PROCESSING,
              style:TextStyle(color: Colors.white,)
              
            ),
            content: Container(
              margin: EdgeInsets.fromLTRB(0, 10, 0, 10),
              child: Row(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(
                    width: 15,
                  ),
                  Expanded(
                    child: Text(
                      PLEASE_WAIT_WHILE_SAVING_CHANGES,
                      style:TextStyle(color: Colors.white,)
                    ),
                  )
                ],
              ),
            ),
          );
        });
  }
}
