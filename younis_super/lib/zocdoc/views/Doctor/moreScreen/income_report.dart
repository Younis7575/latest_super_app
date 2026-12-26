import 'dart:convert'; 
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/incomeReport.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;
import 'package:shared_preferences/shared_preferences.dart'; 

class IncomeReport extends StatefulWidget {
  const IncomeReport({super.key});

  @override
  State<IncomeReport> createState() => _IncomeReportState();
}

class _IncomeReportState extends State<IncomeReport> {
  String? doctorId;
  bool st = false;
  String showOption = "Today's";

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((pref) {
      setState(() {
        doctorId = pref.getString("userId");
        getIncomeReport("today");
      });
    });
  }

  getIncomeReport(String duration) async {
    setState(() {
      st = false;
    });
    print("Doctor Id -  ${doctorId}");
    final response = await post(Uri.parse("$SERVER_ADDRESS/income_report"),
        headers: await ownServerAuth("$SERVER_ADDRESS/income_report"),
        body: {'doctor_id': doctorId ?? '', 'duration': duration});
    print(response.statusCode);
    print(response.body);

    if (response.statusCode == 200) {
      incomeReport = IncomeReportRes.fromJson(jsonDecode(response.body));
      st = true;
      setState(() {});
    }
  }

  IncomeReportRes incomeReport = IncomeReportRes();

  optionBottomSheet() {
    return showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
            height: 295,
            decoration: BoxDecoration(
              color: PaintColor.bgColor,
              borderRadius: BorderRadius.only(
                  topRight: Radius.circular(15),
                  topLeft: Radius.circular(15)
              ),
            ),
            child: Column(children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                      topRight: Radius.circular(15),
                      topLeft: Radius.circular(15)),
                ),
                height: 60,
                // alignment: Alignment.center,
                child: Stack(
                  children: [
                    Container(
                      height: 60,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Filter Reports by",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF808080),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 60,
                      margin: EdgeInsets.only(right: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          InkWell(
                              onTap: () {
                                Get.back();
                              },
                              child: Image.asset(
                                "assets/moreScreenImages/close.png",
                                width: 30,
                                height: 30,
                              )
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
              CustomOptionTile(() {
                Get.back();
                setState(() {
                  showOption = "Today's";
                });
                getIncomeReport("today");
              }, "Today's Earning Report"),
              CustomOptionTile(() {
                Get.back();
                setState(() {
                  showOption = "Last 7 day's";
                });
                getIncomeReport("last 7 days");
              }, "Last 7 Days Earning Report"),
              CustomOptionTile(() {
                Get.back();
                setState(() {
                  showOption = "Last 30 day's";
                });
                getIncomeReport("last 30 days");
              }, "Last 30 Days Earning Report"),
              CustomOptionTile(() {
                Get.back();
                setState(() {
                  showOption = "";
                });
                _showDateRangePicker(context);
              }, "Select Date Range"),
              SizedBox(
                height: 5,
              ),
            ]));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: PaintColor.bgColor,
        appBar: AppBar(
          backgroundColor: PaintColor.appBarColor,
          flexibleSpace: header(),
        ),
        body:  
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomOutline( 
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                    decoration: BoxDecoration(
                        color: Colors.transparent
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            st
                                ? incomeReport.success.toString() == "0"
                                    ? Text(
                                        "0 $CURRENCY",
                              style:TextStyle(color: PaintColor.textColor,),
                                      )
                                    : Text(
                                        "${double.parse("${incomeReport.data!.totalIncome}").toStringAsFixed(1)} $CURRENCY",
                              style:TextStyle(color:  PaintColor.textColor),
                                      )
                                : Container(),
                            // Expanded(
                            //   child:
                            Text(
                              "$showOption total income",
                              style:TextStyle(color: PaintColor.textColor),
                            ),
                            // ),
                          ],
                        ),
                        SizedBox(
                          width: 15,
                        ),
                        // InkWell(
                        //     onTap: () {
                        //       optionBottomSheet();
                        //     },
                        //     child: Image.asset(
                        //       "assets/moreScreenImages/dots.png",
                        //       width: 25,
                        //       height: 25,
                        //     ))
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 15, bottom: 5),
                  child: Text(
                    DETAILED_REPORTS,
                    style:TextStyle(color:  PaintColor.textColor),
                  ),
                ),
                st
                    ? incomeReport.success.toString() == "0"
                        ? Container(
                            height: Get.height * 0.5,
                            alignment: Alignment.center,
                            child: Text("$showOption $YOU_HAVE_NOT_ANY_INCOME",
                              style:TextStyle(color:  PaintColor.textColor),
                            ),
                          )
                        : Expanded(
                            child: ListView.builder(
                            itemCount: incomeReport.data!.incomeRecord!.length,
                            itemBuilder: (context, index) {
                              return Container(
                                height: 50,
                                margin: EdgeInsets.fromLTRB(10, 5, 10, 5),
                                decoration: BoxDecoration(
                                    color: PaintColor.appBarColor,
                                    ),
                                child: Container(
                                  margin: EdgeInsets.fromLTRB(16, 0, 16, 0),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "${incomeReport.data!.incomeRecord![index].date.toString().substring(8, 10)}/${incomeReport.data!.incomeRecord![index].date.toString().substring(5, 7)}/${incomeReport.data!.incomeRecord![index].date.toString().substring(0, 4)}",
                                        style:TextStyle(color:  PaintColor.textColor),
                                      ),
                                      Text(
                                        "${double.parse("${incomeReport.data!.incomeRecord![index].amount}").toStringAsFixed(1)} $CURRENCY",
                                        style:TextStyle(color:  PaintColor.textColor),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ))
                    : Container(
                        height: Get.height * 0.5,
                        alignment: Alignment.center,
                        child: CircularProgressIndicator(color: PRIMARY),
                      ),
              ],
            ),
         
      ),
    );
  }

  DateTimeRange? selectedDateRange;

  void _showDateRangePicker(BuildContext context) async {
    final initialDateRange = DateTimeRange(
      start: DateTime.now().add(Duration(days: -7)),
      end: DateTime.now().add(Duration(days: 7)),
    );

    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime(DateTime.now().year + 5),
      initialDateRange: initialDateRange,
    );

    if (picked != null && picked != selectedDateRange) {
      setState(() {
        selectedDateRange = picked;
      });
      makeApi();
    }
  }

  makeApi() {
    print(
        "Selected Date Range: ${selectedDateRange!.start.toString().substring(0, 10)} to ${selectedDateRange!.end.toString().substring(0, 10)}");
    showOption = "";
    setState(() {});
    getIncomeReport(
        "${selectedDateRange!.start.toString().substring(0, 10)},${selectedDateRange!.end.toString().substring(0, 10)}");
  }

  Widget header() {
    return Stack(
      children: [
       
        Container(
          height: 60,
          color: Theme.of(context).appBarTheme.backgroundColor ,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 55,
              ),
              Text(INCOME_REPORT,
                  style: TextStyle(color: PaintColor.textColor)
              )
            ],
          ),
        ),
      ],
    );
  }
}

class CustomOptionTile extends StatelessWidget {
  final VoidCallback _callback;
  final String text;

  CustomOptionTile(this._callback, this.text);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _callback,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        padding: EdgeInsets.only(
          left: 10,
        ),
        height: 45,
        decoration: BoxDecoration(
            color: PaintColor.appBarColor,
        ),
        alignment: Alignment.centerLeft,
        child: Text("$text",
          style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color),
        ),
      ),
    );
  }
}
