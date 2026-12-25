import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/driver/widgets/busy_indicator.dart';
import 'package:fuodz/services/auth.service.dart'; 
import 'package:fuodz/zocdoc/modals/Call_All_In_One.dart';
import 'package:fuodz/zocdoc/modals/NearbyDoctorClass.dart';
import 'package:fuodz/zocdoc/modals/SearchDoctorClass.dart';
import 'package:fuodz/zocdoc/views/AllAppointments.dart';
import 'package:fuodz/zocdoc/views/DetailsPage.dart';
import 'package:fuodz/zocdoc/views/HomeScreenNearby.dart';
import 'package:fuodz/zocdoc/views/SearchedScreen.dart';
import 'package:fuodz/zocdoc/views/SpecialityDoctorsScreen.dart';
import 'package:fuodz/zocdoc/views/SpecialityScreen.dart';
import 'package:fuodz/zocdoc/views/UserAppointmentDetails.dart';
import 'package:fuodz/zocdoc/views/incoming_call_image_name.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';
import '../en.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart' show ownServerAuth;
import 'package:fuodz/social/util/shared_prefs.dart'; 


class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TextEditingController _textController = TextEditingController();
  SearchDoctorClass? searchDoctorClass;
  bool isLoading = false;
  bool isSearching = false;
  bool isErrorInNearby = false;
  bool isNearbyLoading = false;
  NearbyDoctorsClass? nearbyDoctorClass;
  TextField? textField;
  bool isAppointmentExist = false;

  Future? loadAppointments;
  String userId = "";
  bool isLoadingMore = false;
  ScrollController _scrollController = ScrollController();
  ScrollController _scrollController2 = ScrollController();
  String nextUrl = "";
  String searchKeyword = "";
  var _newData = [];
  FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  Position? position;

  bool isLoggedIn = false;

  // final CarouselController sliderController = CarouselController();
  int current = 0;
  bool isErrorInLoading = false;

  List<Speciality> list = [];
  List<BannerList> bannerList = [];
  List<Appointment> AppointmentList = [];
  bool isSpecialityLoading = false;
  bool isBannerLoading = false;

  bool isLoad = false;
  String appName = '';
  final incomingCallManager = Get.put(IncomingManageController());

  void call_3in1_api() async {
    var name = await SharedPrefs().getAppName().toString();
    var appId = await SharedPrefs().getAppId().toString();
    setState(() {
      appName = name;
    });
    String Uri1;
    if (await AuthServices.authenticated()) {
      setState(() {
        isLoggedIn = true;
      });
      var currentUser = await AuthServices.getCurrentUser();
      Uri1 =
          "$SERVER_ADDRESS/data_list?user_id=${currentUser.id}&app_id=$appId";
    } else {
      Uri1 = "$SERVER_ADDRESS/data_list?app_id=$appId";
    }

    final response = await get(Uri.parse(Uri1),
        headers: await ownServerAuth(Uri1));

    if (response.statusCode == 200) {
      bannerList = [];
      list = [];
      AppointmentList = [];
      final responseData = jsonDecode(response.body);
      call_all_api = Call_All_Api.fromJson(responseData);
      bannerList.addAll(call_all_api.data!.banner!);
      list.addAll(call_all_api.data!.speciality!);

      AppointmentList.addAll(call_all_api.data!.appointment!);
      print('Banner list: $bannerList');
      print('Appointment list: $AppointmentList');
      print('Respoce Home: $response');
      print('Appointment list: $responseData');
      refreshController.refreshCompleted();
      isLoad = true;
      setState(() {});
    }
  }

  Call_All_Api call_all_api = Call_All_Api();

  @override
  void initState() {
    super.initState();
    call_3in1_api();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _loadMoreFunc();
      }
    });
  }

  Future<bool> dialogPop() async {
    SharedPreferences.getInstance().then((pref) {
      pref.remove('callSessionCS');
    });
    return true;
  }

  dialog() {
    return Get.defaultDialog(
      onWillPop: dialogPop,
      barrierDismissible: true,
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
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium!.color,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  RefreshController refreshController = RefreshController();

  int x = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      body: SmartRefresher(
        controller: refreshController,
        onRefresh: () => call_3in1_api(),
        enablePullDown: true,
        enablePullUp: false,
        child: Stack(
          children: [
            isSearching
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                              controller: _scrollController,
                              itemCount: _newData.length,
                              itemBuilder: (context, index) {
                                return InkWell(
                                  onTap: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => DetailsPage(
                                                _newData[index]
                                                    .id
                                                    .toString())));
                                  },
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        height: 5,
                                      ),
                                      Container(
                                        color: Theme.of(context).cardColor,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(_newData[index].name,
                                                  style: TextStyle(
                                                      color: Theme.of(context)
                                                          .textTheme
                                                          .bodyMedium!
                                                          .color)),
                                              Icon(
                                                Icons.search,
                                                size: 18,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Divider(
                                          endIndent: 7,
                                          indent: 7,
                                          thickness: 1),
                                    ],
                                  ),
                                );
                              }),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    controller: _scrollController2,
                    child: Column(
                      children: [
                        header(),
                        SizedBox(
                          height:20
                        ),
                        // isLoad
                        //     ? slider()
                        //     : Container(
                        //         height: Get.height * 0.35,
                        //         alignment: Alignment.center,
                        //         child: CircularProgressIndicator()),
                        isLoad
                            ? isLoggedIn
                                ? upCommingAppointments()
                                : Container()
                            : Container(),
                        isLoad ? specialist() : Container(),
                        HomeScreenNearby(_scrollController2),
                      ],
                    ),
                  ),
            // header(),
          ],
        ),
      ),
    );
  }

  slider() {
    return isBannerLoading
        ? Center(
            child: CircularProgressIndicator(),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            child: Container(
              child: CarouselSlider.builder(
                // carouselController: sliderController,
                itemCount: bannerList.length,
                itemBuilder: (context, index, realIndex) {
                  return buildImage(index);
                },
                options: CarouselOptions(
                  viewportFraction: 1,
                  height: 220,
                  initialPage: 0,
                  reverse: false,
                  autoPlay: true,
                  onPageChanged: (index, reason) {
                    changeIndex(index);
                  },
                ),
              ),
            ),
          );
  }

  buildImage(int index) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Stack(
        children: [
          CachedNetworkImage(
            imageUrl: IMAGE + "banner/" + bannerList[index].image!,
            fit: BoxFit.cover,
            imageBuilder: (context, imageProvider) {
              return Container(
                decoration: BoxDecoration(
                    image: DecorationImage(
                  image: imageProvider,
                  fit: BoxFit.fill,
                )),
              );
            },
            placeholder: (context, url) => Container(
              height: 220,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/placeholderimage.png"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            errorWidget: (context, url, err) => Container(
              height: 220,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/home/1.png"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: buildIndicator(),
          )
        ],
      ),
    );
  }

  buildIndicator() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: bannerList.asMap().entries.map((entry) {
            return GestureDetector(
                child: Container(
              width: 12.0,
              height: 12.0,
              margin:
                  const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    current == entry.key ? Colors.black : Colors.grey.shade300,
              ),
            ));
          }).toList()),
    );
  }

  void changeIndex(int index) {
    setState(() {
      current = index;
    });
  }

  specialist() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            SPECIALITY,
            style: Theme.of(context).textTheme.bodyMedium!.apply(
                  fontWeightDelta: 3,
                ),
          ),
          SizedBox(
            height: 10,
          ),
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
              : isSpecialityLoading
                  ? Center(
                      child: CircularProgressIndicator(),
                    )
                  : Container(
                      height: 70,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ListView.separated(
                          itemCount: list.length,
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          SpecialityDoctorsScreen(
                                              list[index].id.toString(),
                                              list[index].name),
                                    ));
                              },
                              child: CustomOutline(
                                // decoration: BoxDecoration(
                                //   color: Theme.of(context).cardColor,
                                // ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  child: Row(
                                    children: [
                                      Container(
                                          height: 25,
                                          width: 25,
                                          child: CachedNetworkImage(
                                            imageUrl:
                                                "${IMAGE}services/${list[index].icon!}",
                                            progressIndicatorBuilder:
                                                (context, url, progress) {
                                              return BusyIndicator();
                                            },
                                            errorWidget:
                                                (context, imageUrl, progress) {
                                              return Icon(Icons.error);
                                            },
                                            fit: BoxFit.cover,
                                          )),
                                      SizedBox(
                                        width: 10,
                                      ),
                                      Text(
                                        list[index].name!,
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .color),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                          separatorBuilder: (BuildContext context, int index) {
                            return SizedBox(
                              width: 10,
                            );
                          },
                        ),
                      ),
                    ),
        ],
      ),
    );
  }

  Widget noAppointment() {
    return Container(
      height: 250,
      margin: EdgeInsets.all(10),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/images/no_appo_img.png"),
            Text(
              YOU_DONOT_HAVE_ANY_UPCOMING_APPOINTMENT,
              style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).textTheme.bodyMedium!.color),
            ),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return Stack(
      children: [
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              children: [
                Container(
                  color: PaintColor.appBarColor,
                  width: double.infinity,
                  child: Row(
                    children: [
                      // Text(
                      //   appName,
                      //   style: TextStyle(
                      //       color: Theme.of(context).textTheme.bodyMedium!.color),
                      // ),
                      Spacer(),
                      IconButton(
                          onPressed: () {
                            // call_3in1_api();
                            Get.back();
                          },
                          icon: Image.asset(
                            gifpath.home2,
                            height: 30,
                            width: 25,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Theme.of(context).primaryColor
                                    : AppColor.shimmerBaseColor,
                          )),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomPaint(
                        painter: CustomSuperForm(),
                        child: textField = TextField(
                          controller: _textController,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.all(10),
                            border: InputBorder.none,
                            hintText: SEARCH_DOCTOR_BY_NAME,
                            hintStyle: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .color),
                            suffixIcon: Container(
                              height: 20,
                              width: 20,
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(13),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    valueColor: isLoading
                                        ? AlwaysStoppedAnimation(
                                            Theme.of(context).hintColor)
                                        : AlwaysStoppedAnimation(
                                            Colors.transparent),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          onChanged: (val) {
                            setState(() {
                              searchKeyword = val;
                              _onChanged(val);
                            });
                          },
                          onSubmitted: (val) {
                            setState(() {
                              searchKeyword = val;
                            });
                          },
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    InkWell( 
                      onTap: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    SearchedScreen(_textController.text)));
                        setState(() {
                          _newData.clear();
                          _textController.clear();
                          _textController.text = "";
                          _onChanged(_textController.text);
                        });
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                            border: Border.all(
                                color: AppColor.primaryColor, width: 0.2)),
                        child: Center(
                            child: Image.asset(
                          gifpath.search1,
                          height: 30,
                          width: 25,
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? Theme.of(context).primaryColor
                                  : AppColor.shimmerBaseColor,
                        )),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget upCommingAppointments() {
    return Container(
      margin: EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(UPCOMING_APPOINTMENTS,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .apply(fontWeightDelta: 3)),
              AppointmentList.length != 0
                  ? InkWell(
                      onTap: () {
                        Get.to(() =>
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //       builder: (context) =>
                            AllAppointments());
                        // );
                      },
                      child: Text(
                        SEE_ALL,
                      ),
                    )
                  : Container(
                      height: 40,
                    )
            ],
          ),
          SizedBox(
            height: 5,
          ),
          AppointmentList.length == 0
              ? CutCard(
                painter: CustomLawyerCard(),
                child: Container(
                    width: MediaQuery.of(context).size.width,
                    // decoration: BoxDecoration(
                    //   color: Colors.amber,
                    // ),
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      child: Column(
                        children: [
                          Image.asset("assets/images/no_appo_img.png",color: PaintColor.tranColor,),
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
                                    fontWeight: FontWeight.w500, fontSize: 10),
                              ),
                              SizedBox(
                                width: 3,
                              ),
                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => SpecialityScreen(),
                                      ));
                                },
                                child: Text(
                                  CLICK_HERE,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 10,
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .color),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              )
              : ListView.builder(
                  itemCount:
                      AppointmentList.length > 2 ? 2 : AppointmentList.length,
                  shrinkWrap: true,
                  padding: EdgeInsets.all(0),
                  physics: ClampingScrollPhysics(),
                  itemBuilder: (context, index) {
                    return appointmentListWidget(index, AppointmentList);
                  },
                )
        ],
      ),
    );
  }

  Widget appointmentListWidget(int index, List<Appointment> data) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) =>
                  UserAppointmentDetails(data[index].id.toString())),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CutCard(
          painter: HomeCard(),
          child: Container(
            constraints: const BoxConstraints(minHeight: 112),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                ClipRRect(
                  child: CachedNetworkImage(
                    imageUrl:
                        "$SERVER_ADDRESS/public/upload/doctors/${data[index].doctorls!.image}",
                    height: 70,
                    width: 70,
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
                ),
                SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: Container(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data[index].doctorls!.name!,
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .color)),
                              Text(data[index].departmentName!,
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .color)),
                            ],
                          ),
                        ),
                        Container(
                          child: Text(data[index].doctorls!.address!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color:
                                      Theme.of(context).textTheme.bodyMedium!.color)),
                        ),
                      ],
                    ),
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
                        style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium!.color)),
                    Text(data[index].slot!,
                        style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium!.color)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _onChanged(String value) async {
    if (value.length == 0) {
      setState(() {
        _newData.clear();

        isSearching = false;
      });
    } else {
      setState(() {
        isLoading = true;
        isSearching = true;
      });

      final response =
          await get(Uri.parse("$SERVER_ADDRESS/searchdoctor?term=$value"));
      //         .catchError((e) {
      //   setState(() {
      //     isLoading = false;
      //   });
      //   return e;
      // });
      print('Banner list: $bannerList');
      print('Appointment list: $AppointmentList');
      print('Respoce Home: $response');
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        searchDoctorClass = SearchDoctorClass.fromJson(jsonResponse);

        if (mounted) {
          setState(() {
            _newData.clear();

            _newData.addAll(searchDoctorClass!.data!.doctorData!);
            nextUrl = searchDoctorClass!.data!.links!.last.url!;

            isLoading = false;
          });
        }
      } else {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  _loadMoreFunc() async {
    setState(() {
      isLoadingMore = true;
    });
    call_3in1_api();

    final response = await get(Uri.parse("$nextUrl&term=$searchKeyword"));
    print('Banner list: $bannerList');
    print('Appointment list: $AppointmentList');
    print('Respoce Home: $response');
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      searchDoctorClass = SearchDoctorClass.fromJson(jsonResponse);
      print('Banner list: $bannerList');
      print('Appointment list: $AppointmentList');
      print('Respoce Home: $response');
      print('Appointment list: ${response.statusCode}');

      setState(() {
        _newData.addAll(searchDoctorClass!.data!.doctorData!);
        isLoadingMore = false;
        nextUrl = searchDoctorClass!.data!.links!.last.url!;
      });
    }
  }

  void _getLocationStart() async {
    setState(() {
      isErrorInNearby = false;
      isNearbyLoading = true;
    });

    await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high)
        .then((value) {
      setState(() {
        position = value;
      });
    });
    // .catchError((e) {
    //   messageDialog(PERMISSION_NOT_GRANTED, e.toString());
    //   if (mounted) {
    //     setState(() {
    //       isErrorInNearby = true;
    //       isNearbyLoading = false;
    //     });
    //   }
    // });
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
              SuperButton(
                title: OK,
                onPressed: () async {
                  var status = await Permission.location.status;
                  if (status.isPermanentlyDenied) {
                    await pop(animated: true);
                  } else if (!status.isGranted &&
                      s1 == PERMISSION_NOT_GRANTED) {
                    await [
                      Permission.location,
                      Permission.storage,
                    ].request();
                    _getLocationStart();
                  }

                  Navigator.pop(context);
                },
              ),
            ],
          );
        });
  }

  static Future<void> pop({bool? animated}) async {
    await SystemChannels.platform
        .invokeMethod<void>('SystemNavigator.pop', animated);
  }
}
