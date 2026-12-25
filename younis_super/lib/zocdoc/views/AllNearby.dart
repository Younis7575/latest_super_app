import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:convert';
import 'dart:io';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/NearbyDoctorClass.dart';
import 'package:fuodz/zocdoc/views/DetailsPage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import '../../constants/api.dart';
import '../../constants/app_text_styles.dart';

class AllNearby extends StatefulWidget {
  @override
  _AllNearbyState createState() => _AllNearbyState();
}

class _AllNearbyState extends State<AllNearby> {
  bool isErrorInNearby = false;
  bool isNearbyLoading = true;
  List<NearbyData> list = [];
  bool isLoadingMore = false;
  String nextUrl = "";
  bool isErrorInLoading = false;
  String lat = "";
  String lon = "";
  NearbyDoctorsClass? nearbyDoctorsClass;
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _getLocationStart();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        print("Loadmore");
        _loadMoreFunc();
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
          leading: Container(),
          flexibleSpace: header(),
        ),
        body: isErrorInLoading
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
            : SingleChildScrollView(
                controller: _scrollController, child: nearByDoctors()),
      ),
    );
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
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Icon(Icons.arrow_back, color: Colors.white),
              ),
              SizedBox(
                width: 10,
              ),
              Text(
                NEARBY_DOCTORS,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget nearByDoctors() {
    return Container(
      margin: EdgeInsets.fromLTRB(16, 0, 16, 5),
      child: Column(
        children: [
          SizedBox(
            height: 10,
          ),
          isNearbyLoading
              ? Center(
                  child: CircularProgressIndicator(),
                )
              : list == 0
                  ? isErrorInNearby
                      ? Container(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 30,
                                ),
                                Text(
                                  TURN_ON_LOCATION_AND_RETRY,
                                  style: GoogleFonts.poppins(
                                      color: BLACK,
                                      fontWeight: FontWeight.w400,
                                      fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation(
                                Theme.of(context).hintColor),
                            strokeWidth: 2,
                          ),
                        )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: ClampingScrollPhysics(),
                      itemCount:
                          list.length > 4 ? (list.length / 4).floor() : 1,
                      itemBuilder: (context, i) {
                        print((list.length / 4).floor());
                        print((list.length / 4).ceil());
                        return Column(
                          children: [
                            GridView.builder(
                              shrinkWrap: true,
                              physics: ClampingScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent: 200,
                                      childAspectRatio: 0.75,
                                      crossAxisSpacing: 10,
                                      mainAxisSpacing: 10),
                              itemCount: 4,
                              itemBuilder: (BuildContext ctx, index) {
                                return index + (i * 4) > list.length - 1
                                    ? Container()
                                    : nearByGridWidget(
                                        list[index + (i * 4)].image,
                                        list[index + (i * 4)].name,
                                        list[index + (i * 4)].departmentName,
                                        list[index + (i * 4)].id,
                                      );
                              },
                            ),
                          ],
                        );
                      },
                    ),
          nextUrl == "null"
              ? Container()
              : Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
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

  Widget nearByGridWidget(img, name, dept, id) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailsPage(id.toString())),
        );
      },
      child: CutCard(
        painter: SquareCard(),
        child: Column(
          children: [
            Expanded(
              child: CachedNetworkImage(
                // imageUrl: img,
                imageUrl: '${Api.webURL}/assets/uploads/doctor/' + '$img',
                // https://glover.edentech.online/assets/uploads/doctor/1724255001.jpg
                fit: BoxFit.cover,
                width: 250,
                placeholder: (context, url) => Container(
                  color: Colors.transparent,
                  child: Center(
                    child: Image.asset(
                      "assets/images/user_unactive.png",
                      height: 50,
                      width: 50,
                    ),
                  ),
                ),
                errorWidget: (context, url, err) => Container(
                  color: Colors.transparent,
                  child: Center(
                    child: Image.asset(
                      "assets/images/user_unactive.png",
                      height: 50,
                      width: 50,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Text(
              name,
              style: AppTextStyle.head2TextStyle(context),
            ),
            Text(
              dept,
              style: AppTextStyle.head2TextStyle(context),
            ),
          ],
        ),
      ),
    );
  }

  void _getLocationStart() async {
    setState(() {
      isErrorInNearby = false;
      isNearbyLoading = true;
    });
    print('Started');

    Platform.isIOS ? callApi(latitude: 0.0, longitude: 0.0) : null;
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    //     .catchError((e) {
    //   return e;
    // });

    if (position == null) {
      print("position : $position");
      callApi(latitude: 0.0, longitude: 0.0);
    } else {
      callApi(latitude: position.latitude, longitude: position.longitude);
    }
  }

  // callApi({double? latitude, double? longitude}) async {
  //   final response = await get(Uri.parse(Platform.isIOS
  //       ? "$SERVER_ADDRESS/nearbydoctor?lat=${0.0}&lon=${0.0}"
  //       : "$SERVER_ADDRESS/nearbydoctor?lat=${latitude}&lon=${longitude}"));
  //   //     .catchError((e) {
  //   //   setState(() {
  //   //     isErrorInNearby = true;
  //   //   });
  //   //   messageDialog(ERROR, UNABLE_TO_LOAD_DATA_FORM_SERVER);
  //   //   return e;
  //   // });
  //   final jsonResponse = jsonDecode(response.body);
  //   print("B Responce : ${response.body}");
  //   print("B JSON Body : ${jsonResponse.body}");
  //   print("B Status Code : ${response.statusCode}");
  //   print(jsonResponse.toString());
  //   if (response.statusCode == 200 && jsonResponse['status'] == 1) {
  //     setState(() {
  //       lat = latitude.toString();
  //       lon = longitude.toString();
  //       nearbyDoctorsClass = NearbyDoctorsClass.fromJson(jsonResponse);
  //       print("Finished");
  //       list.addAll(nearbyDoctorsClass!.data!.nearbyData!);
  //       nextUrl = nearbyDoctorsClass!.data!.nextPageUrl!;
  //       print(nextUrl);
  //       print("Responce BODY : ${response.body}");
  //       print("JSON BODY : ${jsonResponse.body}");
  //       print("Status Code : ${response.statusCode}");
  //       isNearbyLoading = false;
  //     });
  //     print('A Appointment list: ${response.statusCode}');
  //     print("A Responce BODY : ${response.body}");
  //       print("A JSON BODY : ${jsonResponse.body}");
  //   } else {
  //     setState(() {
  //       isErrorInNearby = true;
  //     });
  //     messageDialog(ERROR, UNABLE_TO_LOAD_DATA_FORM_SERVER);
  //   }
  // }

  callApi({double? latitude, double? longitude}) async {
    final response = await get(Uri.parse(Platform.isIOS
        ? "$SERVER_ADDRESS/nearbydoctor?lat=${0.0}&lon=${0.0}"
        : "$SERVER_ADDRESS/nearbydoctor?lat=${latitude}&lon=${longitude}"));

    final jsonResponse = jsonDecode(response.body);
    print("B Response : ${response.body}");
    print("B JSON Body : ${jsonResponse}"); // Corrected
    print("B Status Code : ${response.statusCode}");

    if (response.statusCode == 200 && jsonResponse['status'] == 1) {
      setState(() {
        lat = latitude.toString();
        lon = longitude.toString();
        nearbyDoctorsClass = NearbyDoctorsClass.fromJson(jsonResponse);
        list.addAll(nearbyDoctorsClass!.data!.nearbyData!);
        nextUrl = nearbyDoctorsClass!.data!.nextPageUrl!;
        isNearbyLoading = false;
      });
    } else {
      setState(() {
        isErrorInNearby = true;
      });
      messageDialog(ERROR, UNABLE_TO_LOAD_DATA_FORM_SERVER);
    }
  }

  messageDialog(String s1, String s2) {
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(s1, style: Theme.of(context).textTheme.bodyLarge),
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
                    var status = await Permission.location.status;
                    if (!status.isGranted && s1 == PERMISSION_NOT_GRANTED) {
                      await [
                        Permission.location,
                        Permission.storage,
                      ].request();
                      _getLocationStart();
                    }
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                  child:
                      Text(OK, style: Theme.of(context).textTheme.bodyLarge)),
            ],
          );
        });
  }

  Future<bool?> _loadMoreFunc() async {
    if (nextUrl != "null") {
      print('loading');
      final response = await get(Uri.parse("$nextUrl&lat=${lat}&lon=${lon}"));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        print('LOAD Respoce Home: ${response.body}');
        print('LOAD Appointment list: ${response.statusCode}');

        setState(() {
          nearbyDoctorsClass = NearbyDoctorsClass.fromJson(jsonResponse);
          print("Finished");
          nextUrl = nearbyDoctorsClass!.data!.nextPageUrl!;
          print(nextUrl);
          list.addAll(nearbyDoctorsClass!.data!.nearbyData!);
        });
      }
    }
    return null;
  }
}
