// ignore_for_file: deprecated_member_use, must_be_immutable

import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/zocdoc/VideoCall/managers/call_manager.dart';
import 'package:fuodz/zocdoc/VideoCall/utils/consts.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/DoctorAppointmentDetailsClass.dart';
import 'package:fuodz/zocdoc/views/my_photo_viewer.dart';
import 'package:cached_network_image/cached_network_image.dart';
// import 'package:connectycube_sdk/connectycube_sdk.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;

class DoctorAppointmentDetails extends StatefulWidget {
  String id;

  DoctorAppointmentDetails(this.id);

  @override
  _DoctorAppointmentDetailsState createState() =>
      _DoctorAppointmentDetailsState();
}

class _DoctorAppointmentDetailsState extends State<DoctorAppointmentDetails> {
  DoctorAppointmentDetailsClass? doctorAppointmentDetailsClass;
  Future? getAppointmentDetails;
  bool areChangesMade = false;
  bool isCompleteError = false;
  File? _image;
  final picker = ImagePicker();
  String? userId;
  String? doctorId;

  fetchAppointmentDetails() async {
    // print(widget.id);
    print('widget id for appointment detail${widget.id}');
    print('call fetchAppointmentDetails');
    final response = await get(
        Uri.parse("$SERVER_ADDRESS/appointmentdetail?id=${widget.id}&type=2"),
        headers: await ownServerAuth("$SERVER_ADDRESS/appointmentdetail?id=${widget.id}&type=2"));
    print(
        Uri.parse("$SERVER_ADDRESS/appointmentdetail?id=${widget.id}&type=2"));
    print(response.request);
    print(response.body);
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);

      if (jsonResponse["success"].toString() == "1") {
        setState(() {
          doctorAppointmentDetailsClass =
              DoctorAppointmentDetailsClass.fromJson(jsonResponse);
        });
        print(
            "Status : ${doctorAppointmentDetailsClass!.data!.status.isBlank}");
        doctorId = jsonResponse['data']['doctor_id'].toString();
        userId = jsonResponse['data']['user_id'].toString();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    print(widget.id);
    getAppointmentDetails = fetchAppointmentDetails();
  }

  Future<bool> _willPopScope() async {
    Navigator.pop(context, areChangesMade);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: WillPopScope(
        onWillPop: _willPopScope,
        child: Scaffold(
          backgroundColor: PaintColor.bgColor,
          appBar: AppBar(
            flexibleSpace: header(),
            leading: Container(),
          ),
          body: FutureBuilder(
            initialData: fetchAppointmentDetails(),
            future: getAppointmentDetails,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                    height: MediaQuery.of(context).size.height,
                    width: MediaQuery.of(context).size.width,
                    child: Center(child: CircularProgressIndicator()));
              } else {
                return Stack(
                  children: [
                    appointmentListWidget(doctorAppointmentDetailsClass!.data!),
                  ],
                );
              }
            },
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
          color: PaintColor.appBarColor,
          child: Row(
            children: [
              SizedBox(
                width: 15,
              ),
              InkWell(
                // The list behind has to know when the status has changed.
                onTap: _willPopScope,
                child: Icon(Icons.arrow_back, color: Colors.white),
              ),
              SizedBox(
                width: 10,
              ),
              Text(
                APPOINTMENT,
                style: TextStyle(
                    color: PaintColor.textColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget appointmentListWidget(Data list) {
    return Column(
      children: [
        Expanded(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CustomOutline(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          child: CachedNetworkImage(
                            imageUrl: Uri.encodeFull(list.userImage ?? ''),
                            height: 75,
                            width: 75,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Theme.of(context).primaryColorLight,
                              child: Center(
                                child: Image.asset(
                                  "assets/images/user_unactive.png",
                                  height: 40,
                                  width: 40,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, err) => Container(
                              color: Theme.of(context).primaryColorLight,
                              child: Center(
                                child: Image.asset(
                                  "assets/images/user_unactive.png",
                                  height: 40,
                                  width: 40,
                                ),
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
                                    Text(list.userName!,
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .color)),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              Container(
                                padding: EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor),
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
                                        list.status! == 0
                                            ? ABSENT
                                            : list.status! == 1
                                                ? RECEIVED
                                                : list.status! == 2
                                                    ? APPROVED
                                                    : list.status! == 3
                                                        ? IN_PROCESS
                                                        : list.status! == 4
                                                            ? COMPLETED
                                                            : REJECTED,
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .color)),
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
                                list.date.toString().substring(8) +
                                    "-" +
                                    list.date.toString().substring(5, 7) +
                                    "-" +
                                    list.date.toString().substring(0, 4),
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .color)),
                            Text(list.slot!,
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .color)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CutCard(
                    painter: CustomLawyerCard(),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      PHONE_NUMBER,
                                      style: TextStyle(
                                          color: PaintColor.textColor,),
                                    ),
                                    SizedBox(
                                      height: 5,
                                    ),
                                    Text(
                                      (list.phone ?? '').toString(),
                                      style: TextStyle(
                                          color: PaintColor.textColor,),
                                    ),
                                  ],
                                ),
                                InkWell(
                                  onTap: () {
                                    launch("tel:" + (list.phone ?? '').toString());
                                  },
                                  child: Image.asset(
                                    "assets/images/phone_button.png",
                                    height: 45,
                                    width: 45,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      EMAIL_ADDRESS,
                                      style: TextStyle(
                                          color: PaintColor.textColor,),
                                    ),
                                    SizedBox(
                                      height: 5,
                                    ),
                                    Text(
                                      list.email ?? '',
                                      style: TextStyle(
                                          color: PaintColor.textColor,),
                                    ),
                                  ],
                                ),
                                InkWell(
                                  onTap: () {
                                    print("pressed");
                                    launch(Uri(
                                      scheme: 'mailto',
                                      path: list.email,
                                    ).toString());
                                  },
                                  child: Image.asset(
                                    "assets/images/email_btn.png",
                                    height: 45,
                                    width: 45,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 15,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      DESCRIPTION,
                                      style: TextStyle(
                                          color: PaintColor.textColor,),
                                    ),
                                    SizedBox(
                                      height: 5,
                                    ),
                                    Text(
                                      list.description ?? '',
                                      style: TextStyle(
                                          color: PaintColor.textColor,),
                                    ),
                                  ],
                                ),
                                Spacer(),

                                /// for navigate to ChatScreen

                                // InkWell(
                                //     onTap: () {
                                //       print(list.connectycubeUserId!);
                                //       _showMyDialog(
                                //           list.connectycubeUserId!.toInt(),
                                //           list);
                                //     },
                                //     child: Container(
                                //         alignment: Alignment.center,
                                //         decoration: BoxDecoration(
                                //           color: Theme.of(context).primaryColor,
                                //         ),
                                //         height: 40,
                                //         width: 45,
                                //         child: Icon(
                                //           Icons.video_call,
                                //           color: AppColor.shimmerBaseColor,
                                //         ))),
                                // SizedBox(
                                //   width: 10,
                                // ),
                                // InkWell(
                                //     onTap: () {
                                //       print("pressed");
                                //       print("live chat pressed");
                                //     },
                                //     child: Container(
                                //         alignment: Alignment.center,
                                //         decoration: BoxDecoration(
                                //           color: Theme.of(context).primaryColor,
                                //         ),
                                //         height: 40,
                                //         width: 45,
                                //         child: Icon(
                                //           Icons.chat,
                                //           color: AppColor.shimmerBaseColor,
                                //         ))),
                            
                            
                            
                              ],
                            ),
                            SizedBox(
                              height: 15,
                            ),
                            (list.prescription ?? '').isNotEmpty
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        PRESCRIPTION,
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodySmall!
                                                .color),
                                      ),
                                      SizedBox(
                                        height: 5,
                                      ),
                                      Stack(
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          MyPhotoView(
                                                              imagePath: list
                                                                  .prescription!)));
                                            },
                                            child: CachedNetworkImage(
                                              imageUrl: list.prescription!,
                                              errorWidget: (context, rsn, err) {
                                                return Center(
                                                  child: Text(
                                                    rsn.toString(),
                                                    style: TextStyle(
                                                        color: PaintColor.textColor),
                                                  ),
                                                );
                                              },
                                              height: 200,
                                              width: double.maxFinite,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          Positioned.fill(
                                              child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 15, vertical: 10),
                                            child: Align(
                                              alignment: Alignment.bottomRight,
                                              child: Container(
                                                height: 50,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.amber,
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    IconButton(
                                                      onPressed: () async {
                                                        print(
                                                            list.prescription);
                                                        Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                                builder: (context) =>
                                                                    MyPhotoView(
                                                                        imagePath:
                                                                            list.prescription!)));
                                                      },
                                                      icon: Icon(
                                                        Icons.open_in_full,
                                                        color: AppColor
                                                            .shimmerBaseColor,
                                                      ),
                                                      iconSize: 20,
                                                      constraints:
                                                          BoxConstraints(
                                                              maxHeight: 40,
                                                              maxWidth: 40),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ))
                                        ],
                                      ),
                                    ],
                                  )
                                : SizedBox(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 10,
        ),
        button(),
      ],
    );
  }

  String? statusToString(int status) {
    switch (status) {
      case 0:
        return ABSENT;
      case 1:
        return RECEIVED;
      case 2:
        return APPROVED;
      case 3:
        return IN_PROCESS;
      case 4:
        return COMPLETED;
      case 5:
        return REJECTED;
    }
    return null;
  }

  Widget button() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: doctorAppointmentDetailsClass!.data!.status == 1
          ? Column(
            
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SuperButton(title: ACCEPT, 
                onPressed: 
                    () {
                      changeStatus("3");
                    },
                ),

           SizedBox(height: 10,),
              SuperButton(title: CANCEL, 
                onPressed: 
                    () {
                     changeStatus("5");
                    },
                ),
             
              ],
            )
          : doctorAppointmentDetailsClass!.data!.status == 3
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: 50,
                      margin: EdgeInsets.fromLTRB(20, 0, 20, 5),
                      child: InkWell(
                        onTap: () {
                          if (doctorAppointmentDetailsClass!.data!.date ==
                              DateTime.now().toString().substring(0, 10)) {
                            print("yes");
                            uploadPrescriptionAndChangeStatus("4");
                          } else {
                            print("no");
                            setState(() {
                              isCompleteError = true;
                            });
                            messageDialog(ERROR,
                                "Appointment is on ${doctorAppointmentDetailsClass!.data!.date}. You can't mark it as Completed today");
                          }
                        },
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey,
                                      offset: Offset(0.0, 1.0),
                                      blurRadius: 6.0,
                                    )
                                  ]),
                            ),
                            Center(
                              child: Text(
                                COMPLETE,
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .color),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Container(
                      height: 50,
                      margin: EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: InkWell(
                        onTap: () {
                          changeStatus("0");
                        },
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey,
                                      offset: Offset(0.0, 1.0),
                                      blurRadius: 6.0,
                                    )
                                  ]),
                            ),
                            Center(
                              child: Text(
                                ABSENT,
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .color),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Container(),
    );
  }

  changeStatus(status) async {
    dialog();
    final response = await post(Uri.parse(
        "$SERVER_ADDRESS/appointmentstatuschange?app_id=${widget.id}&status=$status"),
        headers: await ownServerAuth("$SERVER_ADDRESS/appointmentstatuschange?app_id=${widget.id}&status=$status"));

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'].toString() == "1") {
        Navigator.pop(context);
        //messageDialog(SUCCESSFUL, jsonResponse['msg']);
        setState(() {
          getAppointmentDetails = fetchAppointmentDetails();
          areChangesMade = true;
        });
        return;
      }
    }
    Navigator.pop(context);
    isCompleteError = true;
    messageDialog(ERROR, _reason(response.body));
  }

  String _reason(String body) {
    try {
      final j = jsonDecode(body);
      return '${j['msg'] ?? j['message']}';
    } catch (_) {
      return 'Please try again';
    }
  }

  uploadPrescriptionAndChangeStatus(String status) async {
    await showUploadPrescriptionSheet();
    print('closed');
  }

  uploadPrescription() async {
    dialog();

    var request = http.MultipartRequest(
        'POST', Uri.parse('$SERVER_ADDRESS/appointmentstatuschange'));
    request.fields.addAll({'app_id': '${widget.id}', 'status': '4'});
    request.files.add(
        await http.MultipartFile.fromPath('prescription', '${_image!.path}'));

    request.headers.addAll(await ownServerAuth('$SERVER_ADDRESS/appointmentstatuschange'));
    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(await response.stream.bytesToString());
      if (jsonResponse['success'].toString() == "1") {
        Navigator.pop(context);
        setState(() {
          getAppointmentDetails = fetchAppointmentDetails();
          areChangesMade = true;
        });
      }
    } else {
      Navigator.pop(context);
      isCompleteError = true;
      messageDialog(ERROR, _reason(await response.stream.bytesToString()));
      print(response.reasonPhrase);
    }
  }

  dialog() {
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: PaintColor.appBarColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            title: Text(
              PROCESSING,
              style: GoogleFonts.poppins(),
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
                      PLEASE_WAIT_WHILE_PROCESSING,
                      style: TextStyle(
                          color: PaintColor.textColor),
                    ),
                  )
                ],
              ),
            ),
          );
        });
  }

  messageDialog(String s1, String s2) {
    return showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            title: Text(
              s1,
              style: TextStyle(
                  color: PaintColor.textColor),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s2,
                  style: TextStyle(
                      color: PaintColor.textColor),
                )
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  if (isCompleteError) {
                    Navigator.pop(context);
                  } else {
                    setState(() {
                      getAppointmentDetails = fetchAppointmentDetails();
                    });
                  }
                },
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                ),
                child: Text(
                  OK,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    color: PaintColor.textColor,
                  ),
                ),
              ),
            ],
          );
        });
  }

  double heightOfModalBottomSheet = 130;

  showUploadPrescriptionSheet() {
    return showModalBottomSheet(
      context: context,
      backgroundColor: PaintColor.appBarColor,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              margin: EdgeInsets.all(16),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: PaintColor.bgColor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    UPLOAD_PRESCRIPTION,
                    style: TextStyle(
                        color: PaintColor.textColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 16),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    UPLOAD_PRESCRIPTION_DESC,
                    style: TextStyle(color: PaintColor.textColor, fontSize: 12),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Stack(
                    children: [
                      _image == null
                          ? DottedBorder(
                              borderType: BorderType.RRect,
                              radius: Radius.circular(12),
                              padding: EdgeInsets.all(6),
                              dashPattern: [5, 3, 5, 3],
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(12)),
                                child: InkWell(
                                  onTap: () async {
                                    final pickedFile = await ImagePicker()
                                        .pickImage(
                                            source: ImageSource.gallery,
                                            imageQuality: 25);

                                    if (pickedFile != null) {
                                      setState(() {
                                        _image = File(pickedFile.path);
                                        print(_image!.path);
                                      });
                                      // Navigator.pop(context);
                                    } else {
                                      print('No image selected.');
                                    }
                                  },
                                  child: Container(
                                    height: 144,
                                    width: double.maxFinite,
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.add,
                                            size: 50,
                                            color: AppColor.primaryColor,
                                          ),
                                          Text(
                                            'Choose from gallery',
                                            style: TextStyle(
                                                color: PaintColor.textColor,),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                _image!,
                                height: 166,
                                fit: BoxFit.cover,
                                width: double.maxFinite,
                              ),
                            ),
                      Positioned.fill(
                          child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.amber,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () async {
                                        final pickedFile = await ImagePicker()
                                            .pickImage(
                                                source: ImageSource.camera,
                                                imageQuality: 25);

                                        if (pickedFile != null) {
                                          setState(() {
                                            _image = File(pickedFile.path);
                                            print(_image!.path);
                                          });
                                          // Navigator.pop(context);
                                        } else {
                                          print('No image selected.');
                                        }
                                      },
                                      icon: Icon(
                                        Icons.camera_alt,
                                        color: PaintColor.iconColor2,
                                      ),
                                      iconSize: 20,
                                      constraints: BoxConstraints(
                                          maxHeight: 40, maxWidth: 40),
                                    ),
                                  ],
                                ),
                              ),
                              _image == null
                                  ? SizedBox()
                                  : Container(
                                      height: 50,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColor.primaryColor,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            onPressed: () async {
                                              final pickedFile =
                                                  await ImagePicker().pickImage(
                                                      source:
                                                          ImageSource.gallery,
                                                      imageQuality: 25);

                                              if (pickedFile != null) {
                                                setState(() {
                                                  _image =
                                                      File(pickedFile.path);
                                                  print(_image!.path);
                                                });
                                                // Navigator.pop(context);
                                              } else {
                                                print('No image selected.');
                                              }
                                            },
                                            icon: Icon(
                                              Icons.photo,
                                              color:PaintColor.iconColor2,
                                            ),
                                            iconSize: 20,
                                            constraints: BoxConstraints(
                                                maxHeight: 40, maxWidth: 40),
                                          ),
                                        ],
                                      ),
                                    ),
                              _image == null
                                  ? SizedBox()
                                  : Container(
                                      height: 50,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.amber,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            onPressed: () async {
                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          MyPhotoView2(
                                                            imagePath:
                                                                _image!.path,
                                                            isFromFile: true,
                                                          )));
                                            },
                                            icon: Icon(
                                              Icons.open_in_full,
                                              color: Colors.white,
                                            ),
                                            iconSize: 20,
                                            constraints: BoxConstraints(
                                                maxHeight: 40, maxWidth: 40),
                                          ),
                                        ],
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      )),
                    ],
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  _image == null
                      ? SizedBox()
                      : Container(
                          height: 50,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _image = null;
                              });
                            },
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(25),
                                    color: LIGHT_GREY_TEXT.withOpacity(0.2),
                                  ),
                                ),
                                Center(
                                  child: Text(REMOVE_PRESCRIPTION,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .apply(
                                              color: PaintColor.textColor,
                                              fontSizeDelta: 2)),
                                )
                              ],
                            ),
                          ),
                        ),
                  SizedBox(
                    height: 5,
                  ),
                  Container(
                    height: 50,
                    child: InkWell(
                      onTap: () {
                        if (_image != null) {
                          Navigator.pop(context);
                          uploadPrescription();
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      child: Stack(
                        children: [
                          Center(
                            child: Text(
                                _image != null ? UPLOAD_PRESCRIPTION : CANCEL,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .apply(
                                        color: PaintColor.textColor,
                                        fontSizeDelta: 2)),
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future getImage(bool isFromGallery) async {
    final pickedFile = await ImagePicker().pickImage(
        source: isFromGallery ? ImageSource.gallery : ImageSource.camera,
        imageQuality: 25);

    setState(() {
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
          print(_image!.path);
        });
        // Navigator.pop(context);
      } else {
        print('No image selected.');
      }
    });
  }

  Future<void> _showMyDialog(int callId, data) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Choose call type'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 50,
                      color: AppColor.primaryColor,
                      width: MediaQuery.of(context).size.width / 4,
                      child: InkWell(
                        onTap: () {},
                        child: Stack(
                          children: [
                            Center(
                              child: Icon(
                                Icons.call,
                                color: Colors.white,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Container(
                      height: 50,
                      width: MediaQuery.of(context).size.width / 4,
                      child: InkWell(
                        onTap: () {},
                        child: Stack(
                          children: [
                            Center(
                              child: Icon(
                                Icons.video_call,
                                color: Colors.white,
                              ),
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Future<Map<String, dynamic>> sendCallNotification(
      String token, int type, Data data) async {
    print('send notification call');

    String sessionId =
        "${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(9999999)}";

    String? mytoken;
    String? myconnectCubId;
    String? myName;
    SharedPreferences.getInstance().then((value) {
      value.setString("currentCallToken", token);
      value.setString("currentCallSessionId", sessionId);
      mytoken = value.getString('token');
      int? tmp = value.getInt('pref_user_id');
      myconnectCubId = tmp.toString();
      myName = value.getString('name');
    });

    await FirebaseMessaging.instance.requestPermission(
        sound: true, badge: true, alert: true, provisional: false);

    await http
        .post(
      Uri.parse('https://fcm.googleapis.com/fcm/send'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'key=$serverToken',
      },
      body: jsonEncode(
        <String, dynamic>{
          'priority': 'high',
          'notification': <String, dynamic>{
            'android': <String, String>{},
          },
          'data': <String, String>{
            'callNotification': 1.toString(),
            'click_action': 'FLUTTER_NOTIFICATION_CLICK',
            'body': "data body",
            'title': "data title",
            'type': "calling",
            '$PARAM_SIGNAL_TYPE': "$SIGNAL_TYPE_START_CALL",
            '$PARAM_SESSION_ID': sessionId,
            '$PARAM_CALL_OPPONENTS': data.connectycubeUserId.toString(),
            '$PARAM_CALL_TYPE': type.toString(),
            '$PARAM_CALLER_ID': myconnectCubId!,
            '$PARAM_CALLER_NAME': "$myName",
            'image': "",
            'notificationType': 1.toString(),
            'mytoken': mytoken!,
          },
          'to': token,
        },
      ),
    )
        .then((value) {
      print("\n\nMessage sent : ${value.body}");
      print('send token $token');
    }).catchError((onError) {
      print('\n\n Catch Error on notification $onError');
    });

    final Completer<Map<String, dynamic>> completer =
        Completer<Map<String, dynamic>>();

    return completer.future;
  }
}
