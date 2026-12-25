import 'dart:convert'; 
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/views/incoming_call_image_name.dart';
import 'package:fuodz/zocdoc/modals/DoctorPastAppointmentsClass.dart';
import 'package:fuodz/zocdoc/views/Doctor/DoctorAllAppointments.dart';
import 'package:fuodz/zocdoc/views/Doctor/DoctorAppointmentDetails.dart';
import 'package:fuodz/zocdoc/views/Doctor/DoctorProfileWithRating.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
import 'DoctorChooseYourPlan.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;

class DoctorDashboard extends StatefulWidget {
  @override
  _DoctorDashboardState createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  DoctorPastAppointmentsClass? doctorAppointmentsClass;
  DoctorProfileWithRating? doctorProfileWithRating;
  Future? future;
  Future? future2;
  bool isAppointmentAvailable = false;
  String? doctorId;
  bool isErrorInLoading = false;

  final incomingCallManager = Get.put(IncomingManageController());

  fetchDoctorAppointment() async {
    var currentUser = await AuthServices.getCurrentUser();
    final response = await get(Uri.parse(
        "$SERVER_ADDRESS/doctoruappointment?doctor_id=${currentUser.id}"),
        headers: await ownServerAuth("$SERVER_ADDRESS/doctoruappointment?doctor_id=${currentUser.id}"));
    print(Uri.parse(
        "$SERVER_ADDRESS/doctoruappointment?doctor_id=${currentUser.id}"));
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
    if (response.statusCode == 200) {
      print('status================${response.body}');
      final jsonResponse = jsonDecode(response.body);
      setState(() {
        try {
          doctorProfileWithRating =
              DoctorProfileWithRating.fromJson(jsonResponse);
          // SharedPreferences sp = await SharedPreferences.getInstance();
          // sp.setString('profilePic', doctorProfileWithRating!.data!.image??'');
          print(
              'subscription================${doctorProfileWithRating!.data!.isSubscription}');
          print('subscription================${doctorProfileWithRating!.data}');
          // if(doctorProfileWithRating!.data!.isSubscription == "0"){
          if (doctorProfileWithRating!.data!.isSubscription == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => DoctorChooseYourPlan(
                      doctorUrl:
                          doctorProfileWithRating!.data!.image.toString())),
            );
            print(
                'subscription==============2======${doctorProfileWithRating!.data!.isSubscription}');
          }
          // ;
          print('doctor image is ${doctorProfileWithRating!.data!.image}');
        } catch (E) {
          print('Dashboard error is : ${E}');
        }
      });
    } else {
      setState(() {});
    }
  }

  Future<bool> dialogPop() async {
    print('dialog cancle');
    SharedPreferences.getInstance().then((pref) {
      pref.remove('callSessionCS');
    });
    return true;
  }

  dialog() {
    return Get.defaultDialog(
      onWillPop: dialogPop,
      title: CALL_ACCEPT,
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
                PLEASE_WAIT_CALL_ACCEPT,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    setState(() {
      future2 = fetchDoctorAppointment();
      future = fetchDoctorDetails();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
           backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          DOCTOR_DASHBOARD,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color,),
        ),
         backgroundColor: PaintColor.appBarColor,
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
          height: 60,
          color: Theme.of(context).primaryColor,
          child: Row(
            children: [
              SizedBox(
                width: 15,
              ),
              Text(
                DOCTOR_DASHBOARD,
                style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
              )

            ],
          ),
        ),
      ],
    );
  }

  Widget doctorProfile() {
    return isErrorInLoading
        ? CustomOutline( 
            child: Container(
              color: Colors.transparent,
              child: Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 100,
                      color: LIGHT_GREY_TEXT,
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                      UNABLE_TO_LOAD_DATA_FORM_SERVER,
                    )
                  ],
                ),
              ),
            ),
          )
        : FutureBuilder(
            // initialData: fetchDoctorAppointment(),
            future: future2,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting ||
                  doctorProfileWithRating == null) {
                return Container(
                    height: 100,
                    color: Colors.redAccent,
                    child: Center(
                        child: CircularProgressIndicator(
                      strokeWidth: 2,
                    )));
              }
              return Padding(
                padding: const EdgeInsets.only(top: 20, left: 8, right: 8),
                child: CustomOutline( 
                  child: Row(
                    children: [
                      CachedNetworkImage(
                        imageUrl: doctorProfileWithRating!.data!.image ==
                                "https://demo.freaktemplate.com/bookappointment/public/upload/doctors/user.png"
                            ? ""
                            : doctorProfileWithRating!.data!.image!,
                        height: 85,
                        width: 85,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: PaintColor.tranColor,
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
                            color: PaintColor.tranColor,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Image.asset(
                                "assets/images/user_unactive.png",
                                height: 20,
                                width: 20,
                              ),
                            )),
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
                                    style: TextStyle(color: Theme.of(context).textTheme. bodyLarge!.color),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        doctorProfileWithRating!
                                                .data!.departmentName!.isEmpty
                                            ? SPECIALITY
                                            : doctorProfileWithRating!
                                                .data!.departmentName!,
                                        style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                                      ),
                                      SizedBox(
                                        width: 10,
                                      ),
                                      // Image.asset(
                                      //   "assets/image/star_fill.png",
                                      //   height: 15,
                                      //   width: 15,
                                      // ),
                                      SizedBox(
                                        width: 5,
                                      ),
                                      Text(
                                        double.parse(doctorProfileWithRating!
                                                .data!.avgratting
                                                .toString())
                                            .toString(),
                                        style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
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
                               style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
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
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  APPOINTMENTS,
                  style: TextStyle(color: PaintColor.textColor),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => DoctorAllAppointments()),
                    );
                  },
                  child: Text(
                    SEE_ALL,
                    style: TextStyle(color: PaintColor.textColor),
                  ),
                )
              ],
            ),
            SizedBox(
              height: 5,
            ),
            FutureBuilder(
              initialData: fetchDoctorAppointment(),
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Container(
                    height: 180,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.background,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      child: Image.asset("assets/images/no_appo_img.png"),
                    ),
                  );
                } else if (snapshot.connectionState == ConnectionState.done &&
                    isAppointmentAvailable) {
                  return ListView.builder(
                    itemCount: doctorAppointmentsClass!
                        .data!.doctorAppointmentData!.length,
                    shrinkWrap: true,
                    padding: EdgeInsets.all(0),
                    physics: ClampingScrollPhysics(),
                    itemBuilder: (context, index) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          appointmentListWidget(
                              index,
                              doctorAppointmentsClass!
                                  .data!.doctorAppointmentData!),
                        ],
                      );
                    },
                  );
                } else {
                  return Container(
                    color: Colors.transparent,
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Image.asset("assets/images/no_appo_img.png"),
                        SizedBox(
                          height: 15,
                        ),
                        Text(
                          YOU_DONOT_HAVE_ANY_UPCOMING_APPOINTMENT,
                          style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget appointmentListWidget(int index, List<dynamic> list) {
    return InkWell(
      onTap: () async {
        bool x = false;
        x = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DoctorAppointmentDetails(list[index].id.toString()),
          ),
        );
        if (x) {
          setState(() {
            future = fetchDoctorAppointment();
          });
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: CustomOutline( 
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                CachedNetworkImage(
                  imageUrl: list[index].image ?? " ",
                  height: 75,
                  width: 75,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: PaintColor.tranColor,
                    child: Center(
                      child: Image.asset(
                        "assets/images/user_unactive.png",
                        height: 40,
                        width: 40,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, err) => Container(
                    color: PaintColor.tranColor,
                    child: Center(
                      child: Image.asset(
                        "assets/images/user_unactive.png",
                        height: 40,
                        width: 40,
                      ),
                    ),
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
                              list[index].name,
                              style: TextStyle(color: PaintColor.textColor,),
                            ),
                            Text(
                              list[index].phone,
                              style: TextStyle(color: PaintColor.textColor,),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Container(
                        padding: EdgeInsets.all(5),
                        decoration: BoxDecoration(
                            color: PaintColor.tranColor,),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              "assets/images/time_active.png",
                              height: 13,
                              width: 13,
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            Text(
                              list[index].status,
                              style: TextStyle(color: PaintColor.textColor,),
                            ),
                            SizedBox(
                              width: 5,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 10,
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Icon(Icons.calendar_month_outlined),
                    SizedBox(
                      height: 5,
                    ),
                    Text(
                        list[index].date.toString().substring(8) +
                            "-" +
                            list[index].date.toString().substring(5, 7) +
                            "-" +
                            list[index].date.toString().substring(0, 4),
                        style: Theme.of(context).textTheme.bodySmall),
                    Text(
                      list[index].slot,
                      style: TextStyle(color: PaintColor.textColor,),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
