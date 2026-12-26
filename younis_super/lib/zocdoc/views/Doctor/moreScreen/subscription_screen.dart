import 'package:fuodz/constants/ui_data/super_look.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
import '../../../en.dart';
import '../../../modals/subscriptionlist_model.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;

class SubScriptionScreen extends StatefulWidget {
  const SubScriptionScreen({Key? key}) : super(key: key);

  @override
  State<SubScriptionScreen> createState() => _SubScriptionScreenState();
}

class _SubScriptionScreenState extends State<SubScriptionScreen> {
  String? docId;
  bool isErrorInLoading = false;

  Future? future;
  SubscriptionListModel? subscriptionListModel;
  List<DoctorsSubscription> info = [];
  @override
  void initState() {
     
    super.initState();
    SharedPreferences.getInstance().then((pref) {
      setState(() {
        ///------ doctor id with get api call ---------
        docId = pref.getString("userId") ?? "";
        fetchSubList();
      });
    });
  }

  ///--------- get plan api ---------
  fetchSubList() async {
    isErrorInLoading = true;
    print(
        'fetch package url ------------------------------> ${Uri.parse("$SERVER_ADDRESS/doctor_subscription_list?doctor_id=$docId")}');
    final response =
        // await get(Uri.parse("$SERVER_ADDRESS/doctor_subscription_list?doctor_id=2"))
        await get(Uri.parse(
                "$SERVER_ADDRESS/doctor_subscription_list?doctor_id=$docId"),
        headers: await ownServerAuth("$SERVER_ADDRESS/doctor_subscription_list?doctor_id=$docId"))
            .catchError((e) {
      setState(() {
        isErrorInLoading = true;
      });
      return e;
    });
    print(
        'fetch package url ------------------------------> ${Uri.parse("$SERVER_ADDRESS/doctor_subscription_list?doctor_id=$docId")}');
    try {
      if (response.statusCode == 200) {
        print('status----------${response.body}');
        final jsonResponse = jsonDecode(response.body);
        setState(() {
          subscriptionListModel = SubscriptionListModel.fromJson(jsonResponse);
          print("subscriptionListModel ${subscriptionListModel}");
          info = subscriptionListModel!.data!.doctorsSubscription!;
          isErrorInLoading = false;
        });
      } else {
        setState(() {});
      }
    } catch (e) {
      setState(() {
        isErrorInLoading = false;
      });
    }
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
          isErrorInLoading
              ? Center(
                  child: CircularProgressIndicator(
                  color: SuperLook.green,
                ))
              : info.isEmpty
                  ? Center(
                      child: Text(
                        'No plan needed: your profile is free.',
                        style: TextStyle(color: PaintColor.textColor),
                      ),
                    )
                  : ListView.builder(
                  scrollDirection: Axis.vertical,
                  itemCount: info.length,
                  itemBuilder: (ctx, index) {
                    return GestureDetector(
                      onTap: () {
                    },
                      child: Container(
                        // margin: EdgeInsets.only(top: 20),
                        height: 120.0,
                        width: 300,
          
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ),
                            elevation: 0,
                            child: Container(
                              decoration: BoxDecoration(
          
          
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Container(
                                      height: 70,
                                      width: 70,
                                      decoration: BoxDecoration(
          
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '\$${info[index].price}',
                                        style:TextStyle(color: Theme.of(context).textTheme.bodySmall!.color,)
                                      ),
                                    ),
                                  ),
                                  Container(
                                    // margin: EdgeInsets.all(5),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              '${info[index].month} $Monthly',
                                              style:TextStyle(color: Theme.of(context).textTheme.bodySmall!.color,)
                                            ),
                                            SizedBox(
                                              width: 80,
                                            ),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.circle,
                                                  size: 13,
                                                  color: info[index]
                                                              .status
                                                              .toString() ==
                                                          '1'
                                                      ? SuperLook.green
                                                      : info[index]
                                                                  .status
                                                                  .toString() ==
                                                              '2'
                                                          ? Colors.green
                                                          : info[index]
                                                                      .status
                                                                      .toString() ==
                                                                  '3'
                                                              ? Colors.grey
                                                              : Colors.yellow,
                                                ),
                                                SizedBox(
                                                  width: 5,
                                                ),
                                                Text(
                                                  info[index].status.toString() ==
                                                          '1'
                                                      ? 'Not Active'
                                                      : info[index]
                                                                  .status
                                                                  .toString() ==
                                                              '2'
                                                          ? 'Active'
                                                          : info[index]
                                                                      .status
                                                                      .toString() ==
                                                                  '3'
                                                              ? 'Expire'
                                                              : 'Reject',
                                                  // maxLines: 2,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleMedium!
                                                      .apply(
                                                          color: info[index]
                                                                      .status
                                                                      .toString() ==
                                                                  '1'
                                                              ? SuperLook.green
                                                              : info[index]
                                                                          .status
                                                                          .toString() ==
                                                                      '2'
                                                                  ? Colors.green
                                                                  : info[index]
                                                                              .status
                                                                              .toString() ==
                                                                          '3'
                                                                      ? Colors
                                                                          .grey
                                                                      : Colors
                                                                          .yellow,
                                                          // color:
                                                          // Color(0xffDDDDDD),
                                                          fontSizeFactor: 0.8,
                                                          fontWeightDelta: 2),
                                                ),
                                              ],
                                            )
                                          ],
                                        ),
                                        Text(
                                            '${info[index].date.toString().substring(0, 10)}',
                                           style:TextStyle(color: Theme.of(context).textTheme.bodySmall!.color,)
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
       
    ));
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
                width: 55,
              ),
              Text('Subscription List',
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium!.color,fontSize: 20,fontWeight: FontWeight.bold)
              )
            ],
          ),
        ),
      ],
    );
  }
}
