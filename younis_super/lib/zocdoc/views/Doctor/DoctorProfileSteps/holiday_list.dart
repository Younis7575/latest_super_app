import 'dart:convert';

import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/views/Doctor/DoctorProfileSteps/add_holiday.dart';
import 'package:fuodz/zocdoc/modals/holiday_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;

class HolidayList extends StatefulWidget {
  const HolidayList({Key? key}) : super(key: key);

  @override
  _HolidayListState createState() => _HolidayListState();
}

class _HolidayListState extends State<HolidayList> {
  List<String> months = [
    JANUARY,
    FEBRUARY,
    MARCH,
    APRIL,
    MAY,
    JUNE,
    JULY,
    AUGUST,
    SEPTEMBER,
    OCTOBER,
    NOVEMBER,
    DECEMBER,
  ];

  HolidayModel? holidayModel;
  Future<HolidayModel>? futureHoliday;
  String? doctorId;

  @override
  void initState() {
    SharedPreferences.getInstance().then((pref) {
      setState(() {
        doctorId = pref.getString("userId");
        futureHoliday = loadHolidays();
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body: 
          SafeArea(
            child: FutureBuilder<HolidayModel>(
              future: futureHoliday,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  if (snapshot.data!.data?.isNotEmpty != true) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/no_appo_img.png',
                            width: 250,
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Text(
                            NO_HOLIDAY_SO_FAR,
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          Text(
                            NO_HOLIDAY_SO_FAR_DESC,
                            textAlign: TextAlign.center,
                            style: AppTextStyle.head2TextStyle(context),
                          ),
                          SizedBox(
                            height: 80,
                          ),
                        ],
                      ),
                    );
                  } else {
                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 200),
                      itemCount: snapshot.data!.data!.length,
                      itemBuilder: (context, index) {
                        return holidayCard(
                          snapshot.data!.data![index].id!,
                          DateTime.parse(snapshot.data!.data![index].startDate!),
                          DateTime.parse(snapshot.data!.data![index].endDate!),
                          snapshot.data!.data![index].description!,
                        );
                      },
                    );
                  }
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      snapshot.error.toString(),
                    ),
                  );
                } else {
                  return Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  );
                }
              },
            ),
          ),
       
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 70),
        child: FloatingActionButton(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.zero
          ),
          backgroundColor: PaintColor.PaintNeon,
          child: Icon(
            Icons.add,
            color: WHITE,
          ),
          // backgroundColor: AMBER,
          onPressed: () => openHoliday(AddUpdateHoliday()),
        ),
      ),
    );
  }

  openHoliday(Widget page) async {
    final changed = await Navigator.push(
        context, MaterialPageRoute(builder: (context) => page));
    if (changed == true && mounted) {
      setState(() {
        futureHoliday = loadHolidays();
      });
    }
  }

  holidayCard(
      int id, DateTime startDate, DateTime endDate, String description) {
    return Container(
      width: double.maxFinite,

          // BoxDecoration(color: WHITE, borderRadius: BorderRadius.circular(15)),

      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    startDate == endDate
                        ? Text(
                            "${startDate.day} ${months[startDate.month - 1]} ${startDate.year}",
                      style: AppTextStyle.head2TextStyle(context),
                          )
                        : Text(
                            "${startDate.day} ${months[startDate.month - 1]} ${startDate.year} - ${endDate.day} ${months[endDate.month - 1]} ${endDate.year}",
                      style: AppTextStyle.head2TextStyle(context),
                          ),
                    Text(
                      (startDate.difference(endDate).inDays.abs() + 1)
                              .toString() +
                          ' Days Holiday',
                      style: AppTextStyle.head7TextStyle(context),
                    ),
                  ],
                ),
              ),
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: PaintColor.PaintNeon,
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.edit,
                    color: WHITE,
                  ),
                  onPressed: () => openHoliday(AddUpdateHoliday(
                    holidayId: id,
                    startDate: startDate,
                    endDate: endDate,
                    description: description,
                  )),
                ),
              ),
            ],
          ),
          Divider(
            color: LIGHT_GREY_TEXT,
          ),
          Text(
            description,
            style: AppTextStyle.head2TextStyle(context),
          ),
        ],
      ),
    );
  }

  Future<HolidayModel> loadHolidays() async {
    var request = http.Request(
        'GET', Uri.parse('$SERVER_ADDRESS/getholiday?doctor_id=$doctorId'));

    request.headers.addAll(await ownServerAuth('$SERVER_ADDRESS/getholiday?doctor_id=$doctorId'));
    http.StreamedResponse response = await request.send();
    final jsonResponse = jsonDecode(await response.stream.bytesToString());
    return HolidayModel.fromJson(jsonResponse);
  }
}
