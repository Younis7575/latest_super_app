import 'package:fuodz/constants/app_routes.dart';
import 'dart:convert';
import 'package:fuodz/client/views/pages/splash.page.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/auth.service.dart';

import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/DoctorPastAppointmentsClass.dart';
import 'package:fuodz/zocdoc/views/Doctor/DoctorProfileWithRating.dart';
import 'package:fuodz/zocdoc/views/Doctor/moreScreen/income_report.dart';
import 'package:fuodz/zocdoc/views/Doctor/moreScreen/subscription_screen.dart';

import 'package:cached_network_image/cached_network_image.dart';

import 'package:flutter/material.dart';

import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;


class MoreInfoScreen extends StatefulWidget {
  @override
  _MoreInfoScreenState createState() => _MoreInfoScreenState();
}

class _MoreInfoScreenState extends State<MoreInfoScreen> {
  DoctorPastAppointmentsClass? doctorAppointmentsClass;
  DoctorProfileWithRating? doctorProfileWithRating;
  Future? future;
  Future? future2;
  bool isAppointmentAvailable = false;
  bool isErrorInLoading = false;

  fetchDoctorAppointment() async {
    var currentUser = await AuthServices.getCurrentUser();
    final response = await get(Uri.parse(
        "$SERVER_ADDRESS/doctoruappointment?doctor_id=${currentUser.id}"),
        headers: await ownServerAuth("$SERVER_ADDRESS/doctoruappointment?doctor_id=${currentUser.id}"));
    print('dashboard api -> ${response.request}');
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'].toString() == "1") {
        setState(() {
          isAppointmentAvailable = true;
          doctorAppointmentsClass =
              DoctorPastAppointmentsClass.fromJson(jsonResponse);
        });
      } else {
        setState(() {
          isAppointmentAvailable = false;
        });
      }
    }
  }

  fetchDoctorDetails() async {
    var currentUser = await AuthServices.getCurrentUser();
    print(
        'doctor detail url ->${'$SERVER_ADDRESS/doctordetail?doctor_id=${currentUser.id}'}');
    final response = await get(
        Uri.parse("$SERVER_ADDRESS/doctordetail?doctor_id=${currentUser.id}"),
        headers: await ownServerAuth("$SERVER_ADDRESS/doctordetail?doctor_id=${currentUser.id}"));

    try {
      if (response.statusCode == 200) {
        print("url --> ${response.request!.url}");
        print("body --> ${response.body}");
        final jsonResponse = jsonDecode(response.body);
        setState(() {
          try {
            doctorProfileWithRating =
                DoctorProfileWithRating.fromJson(jsonResponse);

            print('doctor image is ${doctorProfileWithRating!.data!.image}');
          } catch (E) {
            print('Dashboard error is : ${E}');
          }
        });
      } else {
        setState(() {});
      }
    } catch (e) {
      setState(() {
        isErrorInLoading = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    SharedPreferences.getInstance().then((pref) {
      setState(() {
        future = fetchDoctorAppointment();
        future2 = fetchDoctorDetails();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
          backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.bgColor,
        automaticallyImplyLeading: false,
        flexibleSpace: header(),
      ),
      body:  
          SingleChildScrollView(
            child: Column(
              children: [
                doctorProfile(),
                upCommingAppointments(),
              ],
            ),
          ),
        
    ));
  }

  Widget header() {
    return Stack(
      children: [
       
        Container(
          color: PaintColor.appBarColor,
          height: 60,
          child: Row(
            children: [
              SizedBox(
                width: 15,
              ),
              Text(MORE_INFO,
                  style:TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget doctorProfile() {
    return isErrorInLoading
        ? Container(
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 100,
                    color:PaintColor.textColor
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    UNABLE_TO_LOAD_DATA_FORM_SERVER,style:TextStyle(color:PaintColor.textColor),
                  )
                ],
              ),
            ),
          )
        : FutureBuilder(
            future: future2,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done ||
                  doctorProfileWithRating?.data == null) {
                return Container(
                    height: 100,
                    child: Center(
                        child: CircularProgressIndicator(
                      strokeWidth: 2,
                    )));
              }
              return CustomOutline( 
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        child: CachedNetworkImage(
                          imageUrl: doctorProfileWithRating?.data?.image ?? '',
                          height: 85,
                          width: 85,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: PaintColor.textColor,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Image.asset(
                                "assets/images/user_unactive.png",
                                height: 20,
                                width: 20,
                              ),
                            ),
                          ),
                          errorWidget: (context, url, err) => Container(
                              color: PaintColor.textColor,
                              child: Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Image.asset(
                                  "assets/images/user_unactive.png",
                                  height: 20,
                                  width: 20,
                                ),
                              )),
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doctorProfileWithRating!.data!.name!,
                                    style:TextStyle(color:PaintColor.textColor),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        doctorProfileWithRating!
                                                .data!.departmentName!.isEmpty
                                            ? SPECIALITY
                                            : doctorProfileWithRating!
                                                .data!.departmentName!,
                                        style:TextStyle(color:PaintColor.textColor),
                                      ),
                                      SizedBox(
                                        width: 10,
                                      ), 
                                      SizedBox(
                                        width: 5,
                                      ),
                                      Text(
                                        double.parse(doctorProfileWithRating!
                                                .data!.avgratting
                                                .toString())
                                            .toString(),
                                        style:TextStyle(color:PaintColor.textColor),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Container(
                              child: Text(
                                doctorProfileWithRating!.data!.address ??
                                    ADDRESS_GOES_HERE,
                                style:TextStyle(color: PaintColor.textColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                    ],
                  ),
                ),
              );
            });
  }

 

  Widget upCommingAppointments() {
    return Container(
      margin: EdgeInsets.only(top: 15),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.changePasswordRoute);
            },
            child: CustomOutline(
            // size: const Size(150, 150),
            // painter: PaintBox(context),
              child: Container(
                height: 80,
                margin: EdgeInsets.fromLTRB(20, 0, 16, 0),
                decoration: BoxDecoration(
                     ),
                child: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        CHANGE_PASSWORD,
                        style:TextStyle(color: PaintColor.textColor),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 15,
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SubScriptionScreen()),
              );
            },
            child: CustomOutline( 
              child: Container(
               height: 80,
                margin: EdgeInsets.fromLTRB(20, 0, 16, 0),
                decoration: BoxDecoration(
                ),
                child: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        SUBSCRIPTION,
                        style:TextStyle(color: PaintColor.textColor),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 15,
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => IncomeReport()),
              );
            },
            child: CustomOutline(
            // size: const Size(150, 150),
            // painter: PaintBox(context),
              child: Container(
                height: 80,
                margin: EdgeInsets.fromLTRB(20, 0, 16, 0),
                decoration: BoxDecoration(
                    // color: Colors.white, borderRadius: BorderRadius.circular(10)
                ),
                child: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        INCOME_REPORT,
                        style:TextStyle(color: PaintColor.textColor),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 15,
          ),
          GestureDetector(
            onTap: () {
              messageDialog(LOGOUT, ARE_YOU_SURE_TO_LOGOUT);
            },
            child:CustomOutline( 
              child: Container(
               height: 80,
                margin: EdgeInsets.fromLTRB(20, 0, 16, 0),
                decoration: BoxDecoration(
                    ),
                child: Container(
                  margin: EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        LOGOUT,
                        style:TextStyle(color:PaintColor.textColor),
                      ),
                      Icon(Icons.logout_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  messageDialog(String s1, String s2) {
    return showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) {
          return AlertDialog(
            backgroundColor: PaintColor.PaintBlue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.zero
            ),
            title: Text(
              s1,
             style:TextStyle(color: Theme.of(context).textTheme. bodySmall!.color),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s2,
                 style:TextStyle(color: Theme.of(context).textTheme. bodySmall!.color),
                )
              ],
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await AuthServices.logout();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => SplashPage()),
                    (route) => false,
                  );
                },
                style: TextButton.styleFrom(
                  backgroundColor:AppColor.primaryColor,
                  foregroundColor: AppColor.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero
                  )
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.zero
                  ),
                  child: Text(
                    YES,
                    style: TextStyle(color: AppColor.shimmerBaseColor
                    ),
                  ),
                ),
              ),
            ],
          );
        });
  }
}
