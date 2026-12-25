import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:convert';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/UserAppointmentsClass.dart';
import 'package:fuodz/zocdoc/views/UserAppointmentDetails.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/app_text_styles.dart';
import 'SpecialityScreen.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;

class UserPastAppointments extends StatefulWidget {
  @override
  _UserPastAppointmentsState createState() => _UserPastAppointmentsState();
}

class _UserPastAppointmentsState extends State<UserPastAppointments> {
  List<AppointmentData> list = [];
  String? userId;
  Future? loadAppointments;
  bool isAppointmentExist = false;
  bool isLoadingMore = false;
  String nextUrl = "";
  UserAppointmentsClass? userAppointmentsClass;
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((pref) {
      setState(() {
        userId = pref.getString("userId") ?? "";
        print(userId);
        loadAppointments = fetchUpcomingAppointments();
      });
    });
    _scrollController.addListener(() {
      print(_scrollController.position.pixels);
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        //print("Loadmore");
        loadMore();
      }
    });
    //print(widget.userAppointmentsClass.data.length);
  }

  fetchUpcomingAppointments() async {
    var currentUser = await AuthServices.getCurrentUser();
    final response = await get(Uri.parse(
        "$SERVER_ADDRESS/userspastappointment?user_id=${currentUser.id}"),
        headers: await ownServerAuth("$SERVER_ADDRESS/userspastappointment?user_id=${currentUser.id}"));
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'].toString() == "1") {
        setState(() {
          isAppointmentExist = true;
          userAppointmentsClass = UserAppointmentsClass.fromJson(jsonResponse);
          list.addAll(userAppointmentsClass!.data!.appointmentData!);
          nextUrl = userAppointmentsClass!.data!.nextPageUrl!;
        });
      } else {
        setState(() {
          isAppointmentExist = false;
        });
      }
    }
  }

  loadMore() async {
    if (nextUrl != "null") {
      final response = await get(Uri.parse("$nextUrl&user_id=$userId"),
        headers: await ownServerAuth("$nextUrl&user_id=$userId"));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['success'].toString() == "1") {
          setState(() {
            userAppointmentsClass =
                UserAppointmentsClass.fromJson(jsonResponse);
            list.addAll(userAppointmentsClass!.data!.appointmentData!);
            nextUrl = userAppointmentsClass!.data!.nextPageUrl!;
          });
        } else {
          setState(() {});
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: PaintColor.bgColor,
        appBar: AppBar(
          flexibleSpace: header(),
          leading: Container(),
        ),
        body: upCommingAppointments(),
      ),
    );
  }

  Widget header() {
    return Container(
      color: PaintColor.appBarColor,
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            ALL_APPOINTMENTS,
            style:TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color, fontSize: 18),
          )
        ],
      ),
    );
  }

  Widget upCommingAppointments() {
    return  
        SingleChildScrollView(
          controller: _scrollController,
          child: Column( 
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(
                height: 5,
              ),
              FutureBuilder(
                future: loadAppointments,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return  
                        Center(
                          child: CircularProgressIndicator(),
                        );
                       
                  } else if (snapshot.connectionState == ConnectionState.done &&
                      isAppointmentExist) {
                    return ListView.builder(
                      itemCount:
                          nextUrl == "null" ? list.length : list.length + 1,
                      shrinkWrap: true,
                      padding: EdgeInsets.all(0),
                      physics: ClampingScrollPhysics(),
                      itemBuilder: (context, index) {
                        if (list.length == index) {
                          return Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: LinearProgressIndicator(),
                          );
                        } else {
                          return Column(
                            children: [
                              appointmentListWidget(index, list),
                            ],
                          );
                        }
                      },
                    );
                  } else {
                    return  
                        Padding(
                          padding: const EdgeInsets.all(30.0),
                          child: Column(
                            children: [
                              Image.asset("assets/images/no_appo_img.png"),
                              SizedBox(
                                height: 15,
                              ),
                              Text(
                                YOU_DONOT_HAVE_ANY_UPCOMING_APPOINTMENT,
                                style: TextStyle(
                                    fontWeight: FontWeight.w900, fontSize: 11),
                              ),
                              SizedBox(
                                height: 3,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    FIND_BEST_DOCTORS_NEAR_YOU_BY_SPECIALITY,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 10),
                                  ),
                                  SizedBox(
                                    width: 3,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                SpecialityScreen(),
                                          ));
                                    },
                                    child: Text(
                                      CLICK_HERE,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 10,
                                          color: AMBER),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                       
                  }
                },
              ),
            ],
          ),
        );
       
  }

  Widget appointmentListWidget(int index, List<AppointmentData> data) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CustomOutline(
        child: InkWell(
          borderRadius: BorderRadius.circular(0),
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        UserAppointmentDetails(data[index].id.toString())));
          },
          child: Container(
            height: 90,
            margin: EdgeInsets.fromLTRB(0, 5, 0, 5),
            padding: EdgeInsets.all(8), 
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: CachedNetworkImage(
                    imageUrl: data[index].image!,
                    height: 70,
                    width: 70,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => CutCard(
                      painter: HomeCard(),
                      child: Container( 
                        color: Colors.transparent,
                        child: Padding(
                          
                          padding: const EdgeInsets.all(20.0),
                          child: Image.asset(
                            "assets/images/user_unactive.png",
                            height: 20,
                            width: 20,
                          ),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, err) =>CutCard(
                      painter: HomeCard(),
                      child: Container(
                         color: Colors.transparent,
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
                              data[index].name!,
                              style: GoogleFonts.poppins(
                                  color: PaintColor.textColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500),
                            ),
                            Text(
                              data[index].departmentName!,
                              style: GoogleFonts.poppins(
                                  color: BLACK,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400),
                            ),
                          ],
                        ),
                      ),
                      // SizedBox(height: 10,),
                      Container(
                        child: Text(
                          data[index].address!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                              color: PaintColor.textColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w400),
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
                      data[index].date.toString().substring(8) +
                          "-" +
                          data[index].date.toString().substring(5, 7) +
                          "-" +
                          data[index].date.toString().substring(0, 4),
                      style: GoogleFonts.poppins(
                          color: PaintColor.textColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w400),
                    ),
                    Text(
                      data[index].slot!,
                      style: GoogleFonts.poppins(
                          color: BLACK, fontSize: 15, fontWeight: FontWeight.w500),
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
