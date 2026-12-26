import 'dart:convert';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/zocdoc/modals/DoctorPastAppointmentsClass.dart';
import 'package:fuodz/zocdoc/views/Doctor/DoctorAppointmentDetails.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import '../../en.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;

class DoctorPastAppointments extends StatefulWidget {
  @override
  _DoctorPastAppointmentsState createState() => _DoctorPastAppointmentsState();
}

class _DoctorPastAppointmentsState extends State<DoctorPastAppointments> {
  DoctorPastAppointmentsClass? doctorPastAppointmentsClass;
  Future? future;
  String? userId;
  bool isAppointmentAvailable = false;
  String nextUrl = "";
  bool isLoadingMore = false;
  List<DoctorAppointmentData> list = [];
  List<DoctorAppointmentData> list2 = [];
  int page = 0;
  ScrollController _scrollController = ScrollController();

  fetchPastAppointments() async {
    var currentUser = await AuthServices.getCurrentUser();
    setState(() {
      userId = currentUser.id.toString();
    });
    final response = await get(
        Uri.parse("$SERVER_ADDRESS/doctorpastappointment?doctor_id=$userId"),
        headers: await ownServerAuth("$SERVER_ADDRESS/doctorpastappointment?doctor_id=$userId"));
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'].toString() == "1") {
        setState(() {
          isAppointmentAvailable = true;
          doctorPastAppointmentsClass =
              DoctorPastAppointmentsClass.fromJson(jsonResponse);
          nextUrl = doctorPastAppointmentsClass!.data!.nextPageUrl!;
          print(nextUrl);
          list.addAll(
              doctorPastAppointmentsClass!.data!.doctorAppointmentData!);
        });
      } else {
        setState(() {
          isAppointmentAvailable = false;
        });
      }
    }
  }

  loadmore() async {
    list2.clear(); // else the last page was added again at every end of the list
    if (nextUrl != "null") {
      final response = await get(Uri.parse("$nextUrl&doctor_id=$userId"),
        headers: await ownServerAuth("$nextUrl&doctor_id=$userId"));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['success'].toString() == "1") {
          setState(() {
            isLoadingMore = false;
            doctorPastAppointmentsClass =
                DoctorPastAppointmentsClass.fromJson(jsonResponse);
            nextUrl = doctorPastAppointmentsClass!.data!.nextPageUrl!;
            print(nextUrl);
            list2.clear();
            //list.addAll(doctorPastAppointmentsClass.data.doctorAppointmentData);
            list2.addAll(
                doctorPastAppointmentsClass!.data!.doctorAppointmentData!);
          });
        } else {
          setState(() {});
        }
      }
    }
  }

  @override
  void initState() { 
    super.initState();
    setState(() {
      future = fetchPastAppointments();
    });
    _scrollController.addListener(() async {
      //print(_scrollController.position.pixels);
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        //print("Loadmore");
        //await fetchPastAppointments();
        await loadmore();
        print(list.length);
        print(list2.length);
        if (mounted) setState(() => list.addAll(list2));
      }
    });
  }

  @override
  void dispose() {
    
    super.dispose();
    _scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: PaintColor.bgColor,
        appBar: AppBar(
         backgroundColor: PaintColor.appBarColor,
          flexibleSpace: header(),
          leading: Container(),
        ),
        body:  
            SingleChildScrollView(
              controller: _scrollController,
              child: upCommingAppointments(),
            ),
           
      ),
    );
  }

  Widget upCommingAppointments() {
    return Container(
      margin: EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            height: 5,
          ),
          FutureBuilder(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return  
                    Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    );
                  
              } else if (snapshot.hasError) {
                return  
                    Padding(
                      padding: const EdgeInsets.all(30.0),
                      child:
                          Image.asset("assets/images/no_appo_img.png"),
                    );
                  
              } else if (snapshot.connectionState == ConnectionState.done &&
                  isAppointmentAvailable) {
                return ListView.builder(
                  itemCount: nextUrl != "null" ? list.length + 1 : list.length,
                  shrinkWrap: true,
                  padding: EdgeInsets.all(0),
                  physics: ClampingScrollPhysics(),
                  itemBuilder: (context, index) {
                    if (list.length == index) {
                      return Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: 
                            Center(child: CircularProgressIndicator()),
                          
                      );
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        appointmentListWidget(index, list),
                      ],
                    );
                  },
                );
              } else {
                return Container(
                  decoration: BoxDecoration(
                      color: Colors.transparent, 
                  ),
                  padding: EdgeInsets.all(20),
                  child: Column( 
                    children: [
                      Image.asset("assets/images/no_appo_img.png"),
                      SizedBox(
                        height: 15,
                      ),
                      Text(
                        YOU_DONOT_HAVE_ANY_UPCOMING_APPOINTMENT,
                        style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color,
                            fontWeight: FontWeight.w900, fontSize: 11),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
          isLoadingMore
              ? Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: LinearProgressIndicator(),
                )
              : Container(
                  height: 50,
                )
        ],
      ),
    );
  }

  Widget appointmentListWidget(int index, List<dynamic> list) {
    return InkWell(
      onTap: () async {
        final changed = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DoctorAppointmentDetails(list[index].id.toString()),
          ),
        );
        if (changed == true && mounted) {
          this.list.clear();
          setState(() {
            future = fetchPastAppointments();
          });
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CustomOutline( 
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                CachedNetworkImage(
                  imageUrl: list[index].image ?? " ",
                  height: 75,
                  width: 75,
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
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .apply(fontWeightDelta: 5),
                            ),
                            Text(
                              list[index].phone,
                              style: Theme.of(context).textTheme.bodySmall!.apply(
                                    fontWeightDelta: 2,
                                    color: Theme.of(context)
                                        .primaryColorDark
                                        .withOpacity(0.5),
                                  ),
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
                            color: Theme.of(context).primaryColorLight),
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
                              style: Theme.of(context).textTheme.bodySmall!.apply(
                                    fontSizeDelta: 0.5,
                                    fontWeightDelta: 2,
                                  ),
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
                    Text(list[index].slot,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge!
                            .apply(fontWeightDelta: 2)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget header() {
    return Stack(
      children: [
       
        Container(
          height: 60,
          color: Theme.of(context).appBarTheme.backgroundColor,
          child: Row(
            children: [
              SizedBox(
                width: 15,
              ),
              Text(ALL_APPOINTMENTS,
                style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,fontWeight: FontWeight.bold,fontSize: 18),
              )
            ],
          ),
        ),
      ],
    );
  }

  
}
