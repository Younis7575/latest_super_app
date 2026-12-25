import 'dart:convert';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/UserAppointmentsClass.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';

import 'UserAppointmentDetails.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;

class AllAppointments extends StatefulWidget {
  @override
  _AllAppointmentsState createState() => _AllAppointmentsState();
}

class _AllAppointmentsState extends State<AllAppointments> {
  List<AppointmentData> list = [];

  Future? loadAppointments;
  bool isAppointmentExist = false;
  bool isLoadingMore = false;
  String nextUrl = "";
  UserAppointmentsClass? userAppointmentsClass;
  ScrollController _scrollController = ScrollController();

  @override
  initState() {
    super.initState();
    fetchUpcomingAppointments();
    _scrollController.addListener(() {
      print(_scrollController.position.pixels);
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        loadMore();
      }
    });
  }

  fetchUpcomingAppointments() async {
    setState(() {
      isLoadingMore = true;
    });
    User currentUser = await AuthServices.getCurrentUser();

    final response = await get(Uri.parse(
        "$SERVER_ADDRESS/usersuappointment?user_id=${currentUser.id}"),
        headers: await ownServerAuth("$SERVER_ADDRESS/usersuappointment?user_id=${currentUser.id}"));

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'].toString() == "1") {
        setState(() {
          isAppointmentExist = true;
          isLoadingMore = false;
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
    User currentUser = await AuthServices.getCurrentUser();
    if (nextUrl != "null") {
      final response =
          await get(Uri.parse("$nextUrl&user_id=${currentUser.id}"),
        headers: await ownServerAuth("$nextUrl&user_id=${currentUser.id}"));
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
    return Stack(
      children: [
        Container(
          height: 60,
          color: PaintColor.appBarColor,
          
          child: Row(
            children: [
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Navigator.canPop(context)
                    ? Padding(
                        padding: const EdgeInsets.all(15),
                        child: Icon(Icons.arrow_back, color: PaintColor.textColor),
                      )
                    : SizedBox(width: 15),
              ),
              Text(
                ALL_APPOINTMENTS,
                style: TextStyle(color: AppColor.shimmerBaseColor, fontSize: 18),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget upCommingAppointments() {
    return Container(
      margin: EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: isLoadingMore
          ? Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 5,
                  ),
                  list.length != 0
                      ? ListView.builder(
                          itemCount: nextUrl == "null"
                              ? list.length
                              : list.length + 1 + (list.length / 4).floor(),
                          shrinkWrap: true,
                          padding: EdgeInsets.all(0),
                          physics: ClampingScrollPhysics(),
                          itemBuilder: (context, index) {
                            if (list.length == index) {
                              return Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: LinearProgressIndicator(),
                              );
                            } else {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  appointmentListWidget(index, list),
                                ],
                              );
                            }
                          })
                      : Container(
                          height: 180,
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.background,
                              borderRadius: BorderRadius.circular(15)),
                          child: Padding(
                            padding: const EdgeInsets.all(30.0),
                            child: Image.asset(
                                "assets/images/no_appo_img.png"),
                          ),
                        )
                ],
              ),
            ),
    );
  }

  Widget appointmentListWidget(int index, List<AppointmentData> data) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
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
        decoration: BoxDecoration(
          color: PaintColor.appBarColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            CachedNetworkImage(
              imageUrl: data[index].image!,
              height: 70,
              width: 70,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: Theme.of(context).primaryColorLight,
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
                  color: Theme.of(context).primaryColorLight,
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
                          data[index].name!,
                          style: GoogleFonts.poppins(
                              color: PaintColor.textColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w500),
                        ),
                        Text(
                          data[index].departmentName!,
                          style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    child: Text(
                      data[index].address!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                          color: Colors.white70,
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
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w400),
                ),
                Text(
                  data[index].slot!,
                  style: GoogleFonts.poppins(
                      color: PaintColor.textColor, fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
