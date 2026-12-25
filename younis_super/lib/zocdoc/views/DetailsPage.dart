import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:convert';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_long_card.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/client/views/pages/auth/login.page.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_super_btn.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/DoctorDetailsClass.dart';
import 'package:fuodz/zocdoc/views/MakeAppointment.dart';
import 'package:fuodz/zocdoc/views/ReviewsScreen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:url_launcher/url_launcher.dart'; 


class DetailsPage extends StatefulWidget {
  final String id;

  DetailsPage(this.id);

  @override
  _DetailsPageState createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  DoctorDetailsClass? doctorDetailsClass;
  bool isLoading = true;
  bool? isLoggedIn;
  bool isErrorInLoading = false;

  @override
  void initState() {
    super.initState();
    fetchDoctorDetails();
  }

  fetchDoctorDetails() async {
    var logIn = await AuthServices.authenticated();
    setState(() {
      isLoggedIn = logIn;
      isLoading = true;
    });
    final response = await get(
            Uri.parse("$SERVER_ADDRESS/viewdoctor?doctor_id=${widget.id}"))
        .catchError((e) {
      setState(() {
        isErrorInLoading = true;
      });
    });
     print("Responce Detail : ${response.body}"); 
        print("Status Code Detail : ${response.statusCode}");

    print(response.request);

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      doctorDetailsClass = DoctorDetailsClass.fromJson(jsonResponse);
      print(doctorDetailsClass!.data!.avgratting);
      print("Doctor ID ${widget.id}");
       print("Responce Detail : ${response.body}"); 
        print("Status Code Detail : ${response.statusCode}");
      setState(() {
        isLoading = false;
        //doctorDetailsClass.data.avgratting = '3';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: PaintColor.bgColor,
        body: Stack(
          fit: StackFit.expand,
          children: [
          
            isErrorInLoading
                ? Container(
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
                  )
                : !isLoading
                    ? Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  header(),
                                  appointmentListWidget(),
                                  doctorDetails(),
                                  SizedBox(
                                    height: 80,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          button(),
                        ],
                      )
                    : Center(
                        child: CircularProgressIndicator(),
                      ),
            // header(),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: PaintColor.appBarColor,
            borderRadius: BorderRadius.zero,
          ),
          height: 60,
          child: Row(
            children: [
              SizedBox(
                width: 15,
              ),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Icon(Icons.arrow_back,color: PaintColor.textColor,),
              ),
              SizedBox(
                width: 10,
              ),
              Text(
                DOCTOR_DETAILS,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: PaintColor.textColor,
                    fontSize: 22),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget appointmentListWidget() {
    return Container(
      margin: EdgeInsets.fromLTRB(10, 10, 10, 10),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(),
      child: CustomOutline( 
        child: Row(
          children: [
            CachedNetworkImage(
              imageUrl: doctorDetailsClass!.data!.image!,
              height: 80,
              width: 80,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: Colors.transparent,
                child: Center(
                  child: Image.asset(
                    "assets/images/user_unactive.png",
                    height: 40,
                    width: 40,
                  ),
                ),
              ),
              errorWidget: (context, url, err) => Container(
                color: Colors.transparent,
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
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctorDetailsClass!.data!.name!,
                    style: TextStyle(color: PaintColor.textColor,),
                  ),
                  SizedBox(
                    height: 2,
                  ),
                  Text(
                    doctorDetailsClass!.data!.departmentName!,
                   style: TextStyle(color: PaintColor.textColor),
                  ),
                  SizedBox(
                    height: 4,
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Expanded(
                                          child: Image.asset(
                                        doctorDetailsClass!.data!.avgratting ==
                                                null
                                            ? "assets/images/star_no_fill.png"
                                            : doctorDetailsClass!
                                                        .data!.avgratting! >=
                                                    1
                                                ? "assets/images/star_fill.png"
                                                : "assets/images/star_no_fill.png",
                                        height: 17,
                                        width: 17,
                                      )),
                                      Expanded(
                                          child: Image.asset(
                                        doctorDetailsClass!.data!.avgratting ==
                                                null
                                            ? "assets/images/star_no_fill.png"
                                            : doctorDetailsClass!
                                                        .data!.avgratting! >=
                                                    2
                                                ? "assets/images/star_fill.png"
                                                : "assets/images/star_no_fill.png",
                                        height: 17,
                                        width: 17,
                                      )),
                                      Expanded(
                                          child: Image.asset(
                                        // ignore: unnecessary_null_comparison
                                        doctorDetailsClass!.data!.avgratting! ==
                                                null
                                            ? "assets/images/star_no_fill.png"
                                            : doctorDetailsClass!
                                                        .data!.avgratting! >=
                                                    3
                                                ? "assets/images/star_fill.png"
                                                : "assets/images/star_no_fill.png",
                                        height: 17,
                                        width: 17,
                                      )),
                                      Expanded(
                                          child: Image.asset(
                                        doctorDetailsClass!.data!.avgratting ==
                                                null
                                            ? "assets/images/star_no_fill.png"
                                            : doctorDetailsClass!
                                                        .data!.avgratting! >=
                                                    4
                                                ? "assets/images/star_fill.png"
                                                : "assets/images/star_no_fill.png",
                                        height: 17,
                                        width: 17,
                                      )),
                                      Expanded(
                                          child: Image.asset(
                                        doctorDetailsClass!.data!.avgratting ==
                                                null
                                            ? "assets/images/star_no_fill.png"
                                            : doctorDetailsClass!
                                                        .data!.avgratting! >=
                                                    5
                                                ? "assets/images/star_fill.png"
                                                : "assets/images/star_no_fill.png",
                                        height: 17,
                                        width: 17,
                                      )),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 1.5,
                                  )
                                ],
                              ),
                            ),
                            Text(
                              " (${doctorDetailsClass!.data!.totalReview} $REVIEWS)",
                              style: TextStyle(color: PaintColor.textColor),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => ReviewsScreen(
                                            doctorDetailsClass!.data!.id
                                                .toString())));
                              },
                              child: Text(
                                "$SEE_ALL_REVIEW",
                                style: TextStyle(color: PaintColor.textColor),
                              ),
                            ),
                            SizedBox(
                              width: 10,
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                  //SizedBox(height: 5,),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget doctorDetails() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: CutCard( 
        painter: CustomLongCard(), 
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        PHONE_NUMBER,
                        style: TextStyle(color: PaintColor.textColor),
                      ),
                      //SizedBox(height: 8,),
                      Text(
                        doctorDetailsClass!.data!.phoneno!,
                       style: TextStyle(color: PaintColor.textColor),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () {
                      launchUrl(
                          Uri.parse("tel://${doctorDetailsClass!.data!.phoneno!}"));
                    },
                    child: CustomOutline(
                      child: Container(
                        // color: Theme.of(context).primaryColor,
                        height: 50,
                        width: 50,
                        child: Center(child: Icon(Icons.phone)),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 15,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctorDetailsClass!.data!.aboutus == null ? " " : ABOUT_US,
                    style: TextStyle(color: PaintColor.textColor),
                  ),
                  //SizedBox(height: 8,),
                  Text(
                    doctorDetailsClass!.data!.aboutus == null
                        ? " "
                        : doctorDetailsClass!.data!.aboutus.toString(),
                    style: TextStyle(color: PaintColor.textColor),
                  ),
                ],
              ),
              SizedBox(
                height: 15,
              ),
              Container(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              doctorDetailsClass!.data!.address == null
                                  ? Container()
                                  : Container(
                                      child: Image.asset(
                                        "assets/images/location_pin.png",
                                        height: 15,
                                        width: 15,
                                      ),
                                    ),
                              SizedBox(
                                width: 5,
                              ),
                              Text(
                                doctorDetailsClass!.data!.address == null
                                    ? " "
                                    : ADDRESS,
                               style: TextStyle(color: PaintColor.textColor),
                              ),
                            ],
                          ),
                          Container(
                            margin: EdgeInsets.fromLTRB(20, 0, 0, 0),
                            child: Text(
                              doctorDetailsClass!.data!.address == null
                                  ? " "
                                  : doctorDetailsClass!.data!.address.toString(),
                              style: TextStyle(color: PaintColor.textColor),
                            ),
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Row(
                            children: [
                              doctorDetailsClass!.data!.workingTime == null
                                  ? Container()
                                  : Image.asset(
                                      "assets/images/time_active.png",
                                      height: 15,
                                      width: 15,
                                    ),
                              SizedBox(
                                width: 5,
                              ),
                              Text(
                                doctorDetailsClass!.data!.workingTime == null
                                    ? " "
                                    : WORKING_TIME,
                                style: TextStyle(color: PaintColor.textColor),
                              ),
                            ],
                          ),
                          Container(
                            margin: EdgeInsets.fromLTRB(20, 0, 0, 0),
                            child: Text(
                              doctorDetailsClass!.data!.workingTime == null
                                  ? " "
                                  : doctorDetailsClass!.data!.workingTime
                                      .toString(),
                             style: TextStyle(color: PaintColor.textColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 50,
                    ),
                    Expanded(
                        flex: 2,
                        child: InkWell(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                //width: 100,
                                child: InkWell(
                                  onTap: () {
                                    openMap(
                                        double.parse(
                                            doctorDetailsClass!.data!.lat!),
                                        double.parse(
                                            doctorDetailsClass!.data!.lon!));
                                  },
                                  child: Container(
                                    color: Theme.of(context).cardColor,
                                    child: Stack(
                                      children: [
                                        doctorDetailsClass!.data!.address == null
                                            ? Container()
                                            : Container(
                                                decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.zero,
                                                    color: Colors.red),
                                                child: Image.asset(
                                                  "assets/images/map_icon.png",
                                                  height: 20,
                                                  width: 20,
                                                ),
                                              ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
              SizedBox(
                height: 15,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctorDetailsClass!.data!.services == null ? " " : SERVICES,
                    style: TextStyle(color: PaintColor.textColor),
                  ),
                  //SizedBox(height: 8,),
                  Text(
                    doctorDetailsClass!.data!.services == null
                        ? ""
                        : doctorDetailsClass!.data!.services.toString(),
                   style: TextStyle(color: PaintColor.textColor),
                  ),
                  SizedBox(
                    height: 8,
                  ),
                  Text(
                    doctorDetailsClass!.data!.healthcare == null
                        ? " "
                        : HEALTH_CARE,
                    style: TextStyle(color: PaintColor.textColor),
                  ),
                  //SizedBox(height: 8,),
                  Text(
                    doctorDetailsClass!.data!.healthcare == null
                        ? " "
                        : doctorDetailsClass!.data!.healthcare.toString(),
                   style: TextStyle(color: PaintColor.textColor),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget button() {
  return Align(
    alignment: Alignment.bottomCenter,
    child: InkWell(
      onTap: () {
        if (!isLoggedIn!) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => LoginPage()),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MakeAppointment(
                widget.id,
                doctorDetailsClass!.data!.name!,
                doctorDetailsClass!.data!.consultationFee!,
              ),
            ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
                   decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/icon/pngbutton.png"),  
          fit: BoxFit.cover,  
        ),
      ), // Adjust the height as needed
          alignment: Alignment.center, // Center the content inside the container
          child: Text(
            isLoggedIn! ? BOOK_NOW : LOGIN_TO_BOOK_APPOINTMENT,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              color: PaintColor.textColor,
              fontSize: 14,
            ),
          ),
        ),
      ),
    ),
  );
}


    // Widget button() {
    //   return Align(
    //     alignment: Alignment.bottomCenter,
    //     child: InkWell(
    //       onTap: () {
    //         if (!isLoggedIn!) {
    //           Navigator.push(
    //             context,
    //             MaterialPageRoute(builder: (context) => LoginPage()),
    //           );
    //         } else {
    //           Navigator.push(
    //             context,
    //             MaterialPageRoute(
    //                 builder: (context) => MakeAppointment(
    //                     widget.id,
    //                     doctorDetailsClass!.data!.name!,
    //                     doctorDetailsClass!.data!.consultationFee!)),
    //           );
    //         }
    //       },
    //       child: Padding(
    //         padding: const EdgeInsets.all(20),
    //         child: CustomPaint(
    //           painter: CustomSuperBTN(),
    //           child: Stack(
    //             children: [
    //               Center(
    //                 child: Row(
    //                   children: [
    //                     Container(
    //                       padding: EdgeInsets.fromLTRB(20, 5, 0, 5),
    //                       child: Column(
    //                         crossAxisAlignment: CrossAxisAlignment.start,
    //                         mainAxisSize: MainAxisSize.min,
    //                         children: [
    //                           // Text(
    //                           //   "${CURRENCY.trim()}${doctorDetailsClass!.data!.consultationFee ?? NOT_SPECIFIED}",
    //                           //   style: GoogleFonts.poppins(
    //                           //       fontWeight: FontWeight.w500,
    //                           //       color: PaintColor.textColor,
    //                           //       fontSize: 18),
    //                           // ),
    //                           // Text(
    //                           //   APPOINTMENT_FEE,
    //                           //   style: GoogleFonts.poppins(
    //                           //       fontWeight: FontWeight.w500,
    //                           //       color: PaintColor.textColor,
    //                           //       fontSize: 9),
    //                           // ),
    //                         ],
    //                       ),
    //                     ),
    //                     // SizedBox(
    //                     //   width: 5,
    //                     // ),
                      
    //                     Expanded(child: SizedBox()),
    //                     Text(
    //                       isLoggedIn! ? BOOK_NOW : LOGIN_TO_BOOK_APPOINTMENT,
    //                       style: GoogleFonts.poppins(
    //                           fontWeight: FontWeight.w500,
    //                           color: PaintColor.textColor,
    //                           fontSize: 14),
    //                     ),
    //                     SizedBox(
    //                       width: 12,
    //                     ),
    //                   ],
    //                 ),
    //               )
    //             ],
    //           ),
    //         ),
    //       ),
    //     ),
    //   );
    // }

  Future<void> openMap(double latitude, double longitude) async {
    print("opening map");
    String googleUrl =
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    if (await canLaunch(googleUrl)) {
      await launch(googleUrl);
    } else {
      print("Could not open the map");
      throw 'Could not open the map.';
    }
  }

  _launchMaps() async {
    print('launching maps');
    String googleUrl =
        'comgooglemaps://?center=${doctorDetailsClass!.data!.lat},${doctorDetailsClass!.data!.lon}';
    String appleUrl =
        'https://maps.apple.com/?sll=${doctorDetailsClass!.data!.lat},${doctorDetailsClass!.data!.lon}';
    if (await canLaunch("comgooglemaps://")) {
      print('launching com googleUrl');
      await launch(googleUrl);
    } else if (await canLaunch(appleUrl)) {
      print('launching apple url');
      await launch(appleUrl);
    } else {
      print('launching apple url');
      throw 'Could not launch url';
    }
  }

  messageDialog(String s1, String s2) {
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(
              s1,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s2,
                  style: Theme.of(context).textTheme.bodyLarge,
                )
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                  // color: Theme.of(context).primaryColor,
                  child:
                      Text(OK, style: Theme.of(context).textTheme.bodyLarge)),
            ],
          );
        });
  }
}
