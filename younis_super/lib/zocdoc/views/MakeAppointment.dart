import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:convert';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_super_btn.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_buttons.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/zocdoc/PaymentGateways/MyCardDetails.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/MakeAppointmentClass.dart';
import 'package:fuodz/zocdoc/tab_bar.dart';
import 'package:fuodz/zocdoc/views/UserAppointmentDetails.dart';
// import 'package:connectycube_sdk/connectycube_chat.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/app_text_styles.dart';
import 'Doctor/InAppWebiewSubscribtionScreen.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;

class MakeAppointment extends StatefulWidget {
  final String id;
  final String name;
  final String consultationFee;

  MakeAppointment(this.id, this.name, this.consultationFee);

  @override
  _MakeAppointmentState createState() => _MakeAppointmentState();
}

class _MakeAppointmentState extends State<MakeAppointment> {
  DateTime dateTime = DateTime.now();
  MakeAppointmentClass? makeAppointmentClass;
  bool isLoading = true;
  bool isLoading1 = true;
  bool istimingSlotLoading = true;
  bool isNoSlot = false;
  bool isNoTimingSlot = false;
  String description = "";
  String userId = "";
  String doctorId = "";
  String date = "";
  String slotId = "";
  String slotName = "";
  bool isPhoneError = false;
  ScrollController scrollController = ScrollController();
  bool isAppointmentMadeSuccessfully = false;
  String AppointmentId = "";
  TextEditingController textEditingController = TextEditingController();

  List<String> days = [
    SUNDAY,
    MONDAY,
    TUESDAY,
    WEDNESDAY,
    THURSDAY,
    FRIDAY,
    SATURDAY,
    SUNDAY,
  ];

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

  List<bool> isSelected = [false];
  List<bool> selectedSlot = [];
  List<bool> selectedTimingSlot = [];
  int previousSelectedIndex = 0;
  int previousSelectedSlot = 0;
  int previousSelectedTimingSlot = 0;
  int currentSlotsIndex = 0;
  bool isDescriptionEmpty = false;
  Future<bool>? checkHolidayFuture;

  @override
  void initState() {
    super.initState();
    initialize();
    setState(() {
      date = dateTime.toString().substring(0, 10);
    });
  }

  initialize() async {
    User currentUser = await AuthServices.getCurrentUser();
    for (int i = 0; i < 30; i++) {
      isSelected.add(false);
    }
    setState(() {
      isSelected[0] = true;
    });

    setState(() {
      textEditingController.text = currentUser.phone;
      userId = currentUser.id.toString();
      doctorId = widget.id;
      checkHolidayFuture = checkIfHoliday(
        date,
        true,
        i: 0,
      );
    });
  }

  getSlots(String dateinside) async {
    print('the id and date is ${widget.id} and ${dateinside}');
    setState(() {
      selectedSlot.clear();
      // isLoading = true;
      isNoSlot = false;
      slotName = "";
      slotId = "";
      currentSlotsIndex = 0;
      previousSelectedTimingSlot = 0;
    });

    final response = await get(Uri.parse("$SERVER_ADDRESS/getslot?doctor_id=${widget.id}&date=$dateinside"));

    print(response.request);
    print(response.body);

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      print(jsonResponse);
      makeAppointmentClass = MakeAppointmentClass.fromJson(jsonResponse);
      if (makeAppointmentClass!.success.toString() == "1") {
        for (int i = 0; i < makeAppointmentClass!.data!.length; i++) {
          setState(() {
            selectedSlot.add(false);
          });
        }
        initializeTimeSlots(0);
        setState(() {
          isLoading = false;
          selectedSlot[0] = true;
          previousSelectedSlot = 0;
        });
      } else {
        setState(() {
          isNoSlot = true;
          isLoading = false;
        });
      }
    }
  }
  void initializeTimeSlots(int index) {
    setState(() {
      selectedTimingSlot.clear();
    });
    print('slot id is ${makeAppointmentClass?.data?[0].slottime?[0].id}');

    if (makeAppointmentClass != null &&
        makeAppointmentClass!.data != null &&
        makeAppointmentClass!.data!.isNotEmpty &&
        makeAppointmentClass!.data!.length > index &&
        makeAppointmentClass!.data![index].slottime != null &&
        makeAppointmentClass!.data![index].slottime!.isNotEmpty) {
      for (int i = 0; i < makeAppointmentClass!.data![index].slottime!.length; i++) {
        setState(() {
          selectedTimingSlot.add(false);
        });
      }
    }

    setState(() {
      currentSlotsIndex = index;
    });
  }

  // initializeTimeSlots(int index) {
  //   setState(() {
  //     selectedTimingSlot.clear();
  //   });
  //   if (makeAppointmentClass!.data![index].slottime!.isNotEmpty) {
  //     for (int i = 0;
  //         i < makeAppointmentClass!.data![index].slottime!.length;
  //         i++) {
  //       setState(() {
  //         selectedTimingSlot.add(false);
  //       });
  //     }
  //   }
  //   setState(() {
  //     currentSlotsIndex = index;
  //     //timingSlotsList(0);
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: PaintColor.bgColor,
        body: Stack(
          fit: StackFit.expand,
          children: [ 
            button(),
            Container(
              margin: EdgeInsets.fromLTRB(0, 0, 0, 80),
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  children: [
                    header(),
                    dayDateList(),
                    !isLoading || !isLoading1
                        ? isNoSlot
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Text(
                                    NO_SLOT_AVAILABLE,
                                    style:
                                        AppTextStyle.head5TextStyle(context),
                                  ),
                                ),
                              )
                            : slotsList()
                        : Center(
                            child: CircularProgressIndicator(),
                          ),
                    //!isLoading ? timingSlotsList() : Container(),
                    SizedBox(
                      height: 80,
                    ),
                  ],
                ),
              ),
            ),
            header(),
          ],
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
                onTap: () {
                  Navigator.pop(context);
                },
                child: Icon(Icons.arrow_back, color: Colors.white),
              ),
              SizedBox(
                width: 10,
              ),
              Text(
                widget.name,
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyMedium!.color, fontSize: 22),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget dayDateList() {
    return Container(
      height: 130, 
      padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
      child: ListView.builder(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          itemCount: 30,
          itemBuilder: (context, index) {
            return dayDateCard(index);
          }),
    );
  }

  Widget dayDateCard(int i) {
    return InkWell(
      onTap: () {
        setState(() {
          // selectedSlot[previousSelectedSlot] = false;
          isSelected[previousSelectedIndex] = false;
          isSelected[i] = !isSelected[i];
          previousSelectedIndex = i;
          date = dateTime.add(Duration(days: i)).toString().substring(0, 10);
          checkHolidayFuture = checkIfHoliday(
            date,
            false,
            i: i,
          );
          print(date);
          print("checkHolidayFuture $checkHolidayFuture");
          // if(checkHolidayFuture == false){
          //   getSlots(dateTime.add(Duration(days: i)).toString().substring(0, 10));
          // }
        });
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CutCard(
          painter: SquareCard(),
          child: Container(
            //height: 90,
            // margin: EdgeInsets.fromLTRB(8, 10, 8, 10),
            decoration: BoxDecoration(
              // border: Border.all(
              //   // color: Colors.amber,
              //   width: 0.3, // Border width
              // ),
              color: isSelected[i] ? Theme.of(context).primaryColor  : Colors.transparent,
            ),
            padding: EdgeInsets.fromLTRB(10, 10, 10, 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  days[dateTime.add(Duration(days: i)).weekday],
                  //days[dateTime.weekday+i < 6 ? dateTime.weekday : i],
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500,
                      color: isSelected[i] ? WHITE : BLACK,
                      fontSize: 10),
                ),
                Text(
                  dateTime.add(Duration(days: i)).day.toString(),
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500,
                      color: isSelected[i] ? WHITE : LIGHT_GREY_TEXT,
                      fontSize: 20),
                ),
                Container(
                  width: 50,
                  child: Divider(
                    color: isSelected[i] ? WHITE : LIGHT_GREY_TEXT,
                    height: 20,
                  ),
                ),
                Text(
                  months[dateTime.add(Duration(days: i)).month - 1].toString() +
                      ", " +
                      dateTime.add(Duration(days: i)).year.toString(),
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500,
                      color: isSelected[i] ? WHITE : LIGHT_GREY_TEXT,
                      fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget slotsList() {
    return FutureBuilder<bool>(
      future: checkHolidayFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          } else if (snapshot.hasData && snapshot.data != null) {
            if (!snapshot.data!) {
              return Column(
                children: [
                  Container(
                    height: 100,
                    padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                    child: ListView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      itemCount: makeAppointmentClass?.data?.length ?? 0,
                      itemBuilder: (context, index) {
                        return slots(index);
                      },
                    ),
                  ),
                  timingSlotsList(currentSlotsIndex),
                  fillUpForm(),
                ],
              );
            } else {
              return Column(
                children: [
                  SizedBox(height: 200),
                  Text(
                    DOCTOR_ON_LEAVE,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      DOCTOR_ON_LEAVE_DESC(date),
                      style: TextStyle(color: LIGHT_GREY_TEXT, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            }
          } else {
            return Center(
              child: Text("Unexpected error occurred."),
            );
          }
        }

      // builder: (context, snapshot) {
      //   if (snapshot.hasData) {
      //     if (!snapshot.data!) {
      //       return Column(
      //         children: [
      //           Container(
      //             height: 100,
      //             padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
      //             child: ListView.builder(
      //                 shrinkWrap: true,
      //                 scrollDirection: Axis.horizontal,
      //                 itemCount: makeAppointmentClass!.data!.length,
      //                 itemBuilder: (context, index) {
      //                   return slots(index);
      //                 }),
      //           ),
      //           timingSlotsList(currentSlotsIndex),
      //           fillUpForm(),
      //         ],
      //       );
      //     } else {
      //       return Column(
      //         children: [
      //           SizedBox(
      //             height: 200,
      //           ),
      //           Text(
      //             DOCTOR_ON_LEAVE,
      //             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      //           ),
      //           Padding(
      //             padding: const EdgeInsets.symmetric(horizontal: 40),
      //             child: Text(
      //               DOCTOR_ON_LEAVE_DESC(date),
      //               style: TextStyle(
      //                 color: LIGHT_GREY_TEXT,
      //                 fontSize: 12,
      //               ),
      //               textAlign: TextAlign.center,
      //             ),
      //           ),
      //         ],
      //       );
      //     }
      //   } else if (snapshot.hasError) {
      //     return Center(
      //       child: Text(snapshot.error.toString()),
      //     );
      //   } else {
      //     return Center(
      //       child: CircularProgressIndicator(
      //         strokeWidth: 2,
      //       ),
      //     );
      //   }
      // },
    );
  }

  Widget slots(int i) {
    return InkWell(
      onTap: () {
        setState(() {
          selectedSlot[previousSelectedSlot] = false;
          selectedSlot[i] = !selectedSlot[i];
          previousSelectedSlot = i;
          initializeTimeSlots(i);
          print("slots $i");
        });
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CutCard(
          painter: RectangleCard(),
          child: Container(
            height: 90,
            margin: EdgeInsets.fromLTRB(8, 10, 8, 10),
            decoration: BoxDecoration(
              color: selectedSlot[i] ? PaintColor.selectedColor : PaintColor.selectedColor,
            ),
            padding: EdgeInsets.all(10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 10,
                ),
                Container(
                  height: 45,
                  width: 45,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: selectedSlot[i] ? WHITE : LIGHT_GREY_SCREEN_BACKGROUND,
                  ),
                  child: Center(
                    child: Image.asset(
                      selectedSlot[i]
                          ? "assets/images/day_active.png"
                          : "assets/images/day_unactive.png",
                    ),
                  ),
                ),
                SizedBox(
                  width: 10,
                ),
                Text(
                  makeAppointmentClass!.data![i].title!,
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500,
                      color: selectedSlot[i] ? WHITE : BLACK,
                      fontSize: 14),
                ),
                SizedBox(
                  width: 15,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget timingSlotsList(int index) {
    print(index);

    if (makeAppointmentClass == null ||
        makeAppointmentClass!.data == null ||
        makeAppointmentClass!.data!.isEmpty ||
        makeAppointmentClass!.data!.length <= index ||
        makeAppointmentClass!.data![index].slottime == null) {
      return Center(
        child: Text("No time slots available"),
      );
    }

    return GridView.count(
      crossAxisCount: 3,
      padding: EdgeInsets.all(10),
      shrinkWrap: true,
      crossAxisSpacing: 5,
      mainAxisSpacing: 5,
      childAspectRatio: 1.8,
      physics: ClampingScrollPhysics(),
      children: makeAppointmentClass!.data![index].slottime!.isEmpty
          ? []
          : List.generate(
          makeAppointmentClass!.data![index].slottime!.length, (ind) => timingSlotsCard(ind, makeAppointmentClass!.data![index].slottime!)),
    );
  }

  // Widget timingSlotsList(int index) {
  //   print(index);
  //   return GridView.count(
  //     crossAxisCount: 3,
  //     padding: EdgeInsets.all(10),
  //     shrinkWrap: true,
  //     crossAxisSpacing: 5,
  //     mainAxisSpacing: 5,
  //     childAspectRatio: 1.8,
  //     physics: ClampingScrollPhysics(),
  //     children: makeAppointmentClass!.data![index].slottime!.isEmpty
  //         ? []
  //         : List.generate(
  //             makeAppointmentClass!.data![index].slottime!.length,
  //             (ind) => timingSlotsCard(
  //                 ind, makeAppointmentClass!.data![index].slottime!)),
  //   );
  // }

  Widget timingSlotsCard(int i, List<Slottime> list) {
    return InkWell(
      onTap: () {
        setState(() {
          print('the slot id is ${list[i].id}');
          if (list[i].isBook == "1") {
            Get.snackbar(NO_SLOT_AVAILABLE, '', colorText: Colors.white, backgroundColor: Colors.black87);
          } else {
            slotId = list[i].id.toString();
            slotName = list[i].name!;
            print("previousSelectedTimingSlot : " + (previousSelectedTimingSlot > list.length ? 0 : previousSelectedTimingSlot)
                    .toString());
            selectedTimingSlot[previousSelectedTimingSlot > list.length
                ? 0
                : previousSelectedTimingSlot] = false;
            selectedTimingSlot[i] = !selectedTimingSlot[i];
            previousSelectedTimingSlot = i;
          }
        });
      },
      borderRadius: BorderRadius.zero,
      child: CutCard(
        painter: RectangleCard(),
        child: Container(
          height: 90,
          margin: EdgeInsets.fromLTRB(5, 5, 5, 5),
          decoration: BoxDecoration(
              color: list[i].isBook == "1"
                  ? Colors.grey.withOpacity(0.1)
                  : selectedTimingSlot[i]
                      ? PaintColor.selectedColor
                      :PaintColor.tranColor,
              borderRadius: BorderRadius.zero),
          padding: EdgeInsets.all(10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                list[i].isBook == "1"
                    ? "assets/images/time_unactive.png"
                    : selectedTimingSlot[i]
                        ? "assets/images/time_active.png"
                        : "assets/images/time_unactive.png",
                height: 15,
                width: 15,
              ),
              SizedBox(
                width: 8,
              ),
              Expanded(
                child: Text(
                  list[i].name!,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    color: list[i].isBook == "0"
                        ? selectedTimingSlot[i]
                            ? PaintColor.textColor
                            : PaintColor.textColor
                        : Colors.grey.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  fillUpForm() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        children: [
          CustomPaint(
            painter: CustomSuperForm(),
            child: TextField(
              keyboardType: TextInputType.phone,
              controller: textEditingController,
              onChanged: (val) {
                setState(() {
                  isPhoneError = false;
                });
              },
              decoration: InputDecoration(
                border: InputBorder.none,
                labelText: PHONE_NUMBER,
                errorText: isPhoneError ? ENTER_VALID_MOBILE_NUMBER : null,
                labelStyle: AppTextStyle.head7TextStyle(context),
              ),
              style: AppTextStyle.head7TextStyle(context),
            ),
          ),
          SizedBox(
            height: 10,
          ),
          CustomPaint(
            painter: CustomSuperForm(),
            child: TextField(
              decoration: InputDecoration(
                border: InputBorder.none,
                labelText: DESCRIPTION,
                errorText: isDescriptionEmpty ? THIS_FIELD_IS_REQUIRED : null,
                labelStyle: AppTextStyle.head7TextStyle(context),
              ),
              style: AppTextStyle.head7TextStyle(context),
              onChanged: (val) {
                setState(() {
                  isDescriptionEmpty = false;
                  description = val;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget button() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.bottomCenter,
        child:  Container(
          height: 50, // without it the button covers the whole page
                   decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/icon/pngbutton.png"),  
          fit: BoxFit.cover,  
        ),
      ),
          child: InkWell(
            onTap: () {
              // print('date');
        
              print("User ID: $userId");
              print("Doctor ID: $doctorId");
              print("Date: $date");
              print("Slot ID: $slotId");
              print("Slot Name: $slotName");
              print("Consultation Fees: ${widget.consultationFee}");
              // print("Payment Method Nonce: ${type == "1" ? (nonce ?? "") : "Not Applicable"}");
              // print("Stripe Token: ${type == "2" ? (nonce ?? "") : "Not Applicable"}");
              // print("Payment Type: $type");
              print("Phone: ${textEditingController.text}");
              print("User Description: $description");
              //bookAppointment();
              processPayment();
            },
            child: Stack(
              children: [ 
                Center(
                  child: Text(
                    MAKE_AN_APPOINTMENT,
                    style:
                        TextStyle(color: AppColor.shimmerBaseColor, fontSize: 18),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  processPayment() async {
    //print("Fee : ${int.parse(widget.consultationFee)}");
    if (slotId.length == 0) {
      messageDialog(ERROR, PLEASE_SELECT_APPOINTMENT_TIME);
    } else if (textEditingController.text.isEmpty || textEditingController.text.length < PHONE_NUMBER_LENGTH) {
      setState(() {
        isPhoneError = true;
        scrollController.animateTo(MediaQuery.of(context).size.height * 0.9, duration: Duration(milliseconds: 500), curve: Curves.easeIn);
      });
    } else if (description.isEmpty) {
      setState(() {
        isDescriptionEmpty = true;
        scrollController.animateTo(MediaQuery.of(context).size.height * 0.9,
            duration: Duration(milliseconds: 500), curve: Curves.easeIn);
      });
    } else {
      bottomSheet();
    }
  }

  bookAppointment({String? nonce, String? type, int? paymentMethod}) async {


    dialog();

    String url = "$SERVER_ADDRESS/bookappointment";
    final response = await post(Uri.parse(url),
        headers: await ownServerAuth(url), body: {
      // "user_id": "100",
      "user_id": userId,
      "doctor_id": doctorId,
      "date": date,
      "slot_id": slotId,
      "slot_name": slotName,
      "consultation_fees": widget.consultationFee,
      "payment_method_nonce": type == "1" ? (nonce ?? "") : "",
      "stripeToken": type == "2" ? (nonce ?? "") : "",
      "payment_type": type,
      "phone": textEditingController.text,
      "user_description": description,
    });

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      print(jsonResponse);
      print(response.body);
      if (jsonResponse["success"].toString() == "1") {
        Navigator.pop(context);
        setState(() {
          // isAppointmentMadeSuccessfully = true;
          AppointmentId = jsonResponse['data'].toString();
        });
        if (type == 'online') {
          String? paymentLink;

          if (selectedPaymentMethod == 3) {
            paymentLink =
                '$SERVER_ADDRESS/paystack-payment?id=$AppointmentId&type=1';
          } else if (selectedPaymentMethod == 4) {
            paymentLink =
                '$SERVER_ADDRESS/rave-payment?id=$AppointmentId&type=1';
          } else if (selectedPaymentMethod == 5) {
            paymentLink =
                '$SERVER_ADDRESS/paytm-payment?id=$AppointmentId&type=1';
          } else if (selectedPaymentMethod == 6) {
            paymentLink =
                '$SERVER_ADDRESS/braintree_payment?id=$AppointmentId&type=1';
          } else if (selectedPaymentMethod == 7) {
            paymentLink =
                '$SERVER_ADDRESS/pay_razorpay?id=$AppointmentId&type=1';
          } else if (selectedPaymentMethod == 8) {
            paymentLink =
                '$SERVER_ADDRESS/stripe-payment?id=$AppointmentId&type=1';
          } else {
            messageDialog(FAIL, FAIL_DES);
          }
          var result = Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => InAppWebViewScreen(
                        url: paymentLink ?? '',
                        isDoctor: 1,
                        AppointmentId: AppointmentId,
                      )));
          print("result $result");
          if (result == 'success') {
            setState(() {
              isAppointmentMadeSuccessfully = true;
            });
            messageDialog(SUCCESSFUL, APPOINTMENT_MADE_SUCCESSFULLY);
          } else if (result == 'fail') {
            print("Else if");
            messageDialog(FAIL, FAIL_DES);
          }
          // else {
          //   print("Else");
          //   messageDialog(FAIL, FAIL_DES);
          // }
        } else {
          isAppointmentMadeSuccessfully = true;
          messageDialog(SUCCESSFUL, APPOINTMENT_MADE_SUCCESSFULLY);
        }

        print(jsonResponse);
      } else if (jsonResponse["success"].toString() == "3") {
        print("Here");
        Navigator.pop(context);
        messageDialog1(ERROR, Safe.str(jsonResponse['register']));
      } else {
        Navigator.pop(context);
        messageDialog(ERROR, Safe.str(jsonResponse['register']));
      }
    }
  }

  Future<bool> checkIfHoliday(String date, bool isFirst, {required int i}) async {
    bool isHoliday = false;
    setState(() {
      isLoading = true;
    });
    print("iiiiii $i");
    var request = http.Request(
        'GET',
        Uri.parse(
            '$SERVER_ADDRESS/checkholiday?doctor_id=$doctorId&date=$date'));

    print(request.url);

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(await response.stream.bytesToString());
      print(response.request);
      print(jsonResponse);
      isHoliday = jsonResponse['success'].toString() == '0' ? true : false;
      // setState(() {
      //   isLoading = false;
      // });
      if (isFirst == true) {
        getSlots(dateTime.toString().substring(0, 10));
      } else {
        getSlots(dateTime.add(Duration(days: i)).toString().substring(0, 10));
      }
    }
    // else{
    //   isHoliday = false;
    //   getSlots(dateTime.add(Duration(days: i)).toString().substring(0, 10));
    // }

    return isHoliday;
  }

  dialog() {
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(
              PROCESSING,
              style: GoogleFonts.nunito(),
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
                      PLEASE_WAIT_WHILE_MAKING_APPOINTMENT,
                      style: GoogleFonts.nunito(fontSize: 12),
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
            backgroundColor: PaintColor.appBarColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            title: Text(
              s1,
              style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s2,
                 style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color),
                )
              ],
            ),
            actions: [
              TextButton(
                
                onPressed: () {
                  if (isAppointmentMadeSuccessfully) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TabsScreen(),
                        ));
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              UserAppointmentDetails(AppointmentId),
                        ));
                  } else {
                    Navigator.pop(context);
                  }
                },
                style: TextButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  backgroundColor: PaintColor.bgColor,
                ),
                child: Text(
                  OK,
                 style: TextStyle(color:PaintColor.textColor),
                ),
              ),
            ],
          );
        });
  }

  messageDialog1(String s1, String s2) {
    return showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            title: Text(
              s1,
              style: GoogleFonts.comfortaa(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyMedium!.color,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s2,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                  ),
                )
              ],
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  // try {
                  //   CubeChatConnection.instance.logout();
                  // } catch (e) {}
                  // await SharedPreferences.getInstance().then((pref) {
                  //   pref.setBool("isLoggedInAsDoctor", false);
                  //   pref.setBool("isLoggedIn", false);
                  //   pref.clear();
                  //   pref.setString("isBack", "1");
                  // });
                },
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                ),
                child: Text(
                  OK,
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    color: BLACK,
                  ),
                ),
              ),
            ],
          );
        });
  }

  messageDialogPayment(String s1, String s2) {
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
                    backgroundColor: WHITE,
                  ),
                  // color: WHITE,
                  child:
                      Text(WAIT, style: Theme.of(context).textTheme.bodyLarge)),
              TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                  // color: Theme.of(context).primaryColor,
                  child:
                      Text(YES, style: Theme.of(context).textTheme.bodyLarge)),
            ],
          );
        });
  }

  int selectedPaymentMethod = 2;

  /// New
  bottomSheet() {
    return showModalBottomSheet(
        isScrollControlled: true,
        context: context,
        shape: RoundedRectangleBorder(),
        backgroundColor: PaintColor.bgColor,
        builder: (context) {
          return StatefulBuilder(builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color:  PaintColor.bgColor,
                  ),
                  margin: EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 15,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.name + "'s " + CONSULTATION_FEE,
                                style: TextStyle(
                                    color:  PaintColor.textColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            SizedBox(
                              width: 20,
                            ),
                            Text(
                              CURRENCY.trim() + (widget.consultationFee),
                              style: GoogleFonts.nunito(
                                  color: AMBER,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold),
                            )
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Divider(
                        color: Colors.grey,
                        thickness: 0.7,
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          SELECT_A_PAYMENT_METHOD.toUpperCase(),
                          style: TextStyle(
                              color:  PaintColor.textColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      paymentMethodCardTile(
                          title: CASH_ON_BOARD,
                          explanation: PAY_ON_VISTING_DOCTOR,
                          index: 2,
                          setState: setState),
                      Divider(
                        color: Colors.grey,
                        thickness: 0.7,
                      ),
                      paymentMethodCardTile(
                          title: PAYSTACK,
                          explanation: ONLINE_EXPLAIN_BOOKING,
                          index: 3,
                          setState: setState),
                      Divider(
                        color: Colors.grey,
                        thickness: 0.7,
                      ),
                      paymentMethodCardTile(
                          title: RAVE,
                          explanation: ONLINE_EXPLAIN_BOOKING,
                          index: 4,
                          setState: setState),
                      Divider(
                        color: Colors.grey,
                        thickness: 0.7,
                      ),
                      paymentMethodCardTile(
                          title: PAYTM,
                          explanation: ONLINE_EXPLAIN_BOOKING,
                          index: 5,
                          setState: setState),
                      Divider(
                        color: Colors.grey,
                        thickness: 0.7,
                      ),
                      paymentMethodCardTile(
                          title: BRAINTREE,
                          explanation: ONLINE_EXPLAIN_BOOKING,
                          index: 6,
                          setState: setState),
                      Divider(
                        color: Colors.grey,
                        thickness: 0.7,
                      ),
                      paymentMethodCardTile(
                          title: RazorpayString,
                          explanation: ONLINE_EXPLAIN_BOOKING,
                          index: 7,
                          setState: setState),
                      Divider(
                        color: Colors.grey,
                        thickness: 0.7,
                      ),
                      paymentMethodCardTile(
                          title: STRIPE,
                          explanation: STRIPE_EXPLANATION,
                          index: 8,
                          setState: setState),
                      Divider(
                        color: Colors.grey,
                        thickness: 0.7,
                      ),
                      SizedBox(
                        height: 10,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child:  Container(
                   decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/icon/pngbutton.png"),  
          fit: BoxFit.cover,  
        ),
      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                    
                          if (selectedPaymentMethod == 2) {
                            bookAppointment(type: "COD");
                          } else {
                            bookAppointment(
                                type: "online",
                                paymentMethod: selectedPaymentMethod);
                          }
                        },
                        child: Stack(
                          children: [
                            Center(
                              child: Text(
                                selectedPaymentMethod == 2
                                    ? MAKE_AN_APPOINTMENT
                                    : PROCESS_PAYMENT,
                                style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w500,
                                    color: AppColor.shimmerBaseColor,
                                    fontSize: 18),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ), 
              ],
            );
          });
        });
  }

  onlinePayment() {
    bookAppointment(type: 'online');
  }

  paymentMethodCardTile(
          {String? title,
          String? explanation,
          int? index,
          StateSetter? setState}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: InkWell(
          onTap: () {
            setState!(() {
              selectedPaymentMethod = index!;
            });
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.only(top: 5),
                padding: EdgeInsets.all(3),
                decoration: BoxDecoration(
                  border: Border.all(color: LIGHT_GREY_TEXT),
                  shape: BoxShape.circle,
                ),
                child: Container(
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: selectedPaymentMethod == index
                        ? AMBER
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SizedBox(
                width: 10,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title!,
                      style:
                          TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                    ),
                    Text(
                      explanation!,
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: LIGHT_GREY_TEXT),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      );

  processStripePaymentAndBookAppointment() async {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => MyCardDetails(true)));
    await Future.delayed(Duration(seconds: 2));
    String token = await Navigator.push(
        context, MaterialPageRoute(builder: (context) => MyCardDetails(false)));
    bookAppointment(nonce: token, type: "2");
  }
}
