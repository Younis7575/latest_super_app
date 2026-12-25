import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:convert';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/NearbyDoctorClass.dart';
import 'package:fuodz/zocdoc/views/AllNearby.dart';
import 'package:fuodz/zocdoc/views/DetailsPage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../constants/app_text_styles.dart';

String lat = "";
String lon = "";
String nextUrl = "";

List<NearbyData> list2 = [];
NearbyDoctorsClass? nearbyDoctorsClass;

class HomeScreenNearby extends StatefulWidget {
  ScrollController scrollController;

  HomeScreenNearby(this.scrollController);

  @override
  _HomeScreenNearbyState createState() => _HomeScreenNearbyState();
}

class _HomeScreenNearbyState extends State<HomeScreenNearby> {
  bool isErrorInNearby = false;
  bool isNearbyLoading = true;

  bool isLoadingMore = false;

  int maxPosition = 0;
  bool isLoadMoreEnable = true;

  @override
  void initState() {
    super.initState();
    _getLocationStart();
    widget.scrollController.addListener(() {
      if (widget.scrollController.position.pixels ==
          widget.scrollController.position.maxScrollExtent) {
        print("Loadmore");
        _loadMoreFunc();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return isErrorInNearby
        ? Container()
        : Stack(
            children: [
              Column(
                children: [
                  SizedBox(
                    height: 10,
                  ),
                  nearByDoctors(),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Doctors",
                      style: AppTextStyle.head1TextStyle(context),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => AllNearby()),
                        );
                      },
                      child: Text(
                        SEE_ALL,
                        style: AppTextStyle.head2TextStyle(context),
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
          GridView.builder(
            shrinkWrap: true,
            physics: ClampingScrollPhysics(),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                childAspectRatio: 0.75,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10),
            itemCount: list2.length,
            itemBuilder: (BuildContext ctx, index) {
              var data = list2[index];
              return nearByGridWidget(
                data.image,
                data.name,
                data.departmentName,
                data.id,
              );
              
            },
          ),
          nextUrl == "null"
              ? Container()
              : Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: CircularProgressIndicator(),
                ),
          isLoadingMore
              ? Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: LinearProgressIndicator(),
                )
              : Container(
                  // height: 50,
                  height: 10,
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
              child: ClipRRect(
                child: CachedNetworkImage(
                  imageUrl: img,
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
            ),
            // SizedBox(
            //   height: 10,
            // ),
            Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.head2TextStyle(context),
            ),
            Text(
              dept,
              style: AppTextStyle.head2TextStyle(context),
            ),
            SizedBox(
              height: 5,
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

    var status = await Permission.location.status;
    if (status.isDenied) {
      await [
        Permission.location,
      ].request();
    }
    status = await Permission.location.status;
    setState(() {});

    print("Here status ${status}");

    if (status.isGranted) {
      print("Here isGranted");
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      callApi(latitude: position.latitude, longitude: position.longitude);
    } else if (status.isPermanentlyDenied) {
      print("Here isPermanentlyDenied");

      messageDialog(PERMISSION_NOT_GRANTED,
          "We required location permission to server you nearby doctors.");
      setState(() {
        isErrorInNearby = true;
      });
      _getLocationStart();
      return;
    } else if (status.isDenied) {
      print("Here is else part");
      messageDialog(PERMISSION_NOT_GRANTED,
          "We required location permission to server you nearby doctors.");
      setState(() {
        isErrorInNearby = true;
      });
    }
  }

  callApi({double? latitude, double? longitude}) async {
    final response = await get(Uri.parse(
            "$SERVER_ADDRESS/nearbydoctor?lat=${latitude}&lon=${longitude}"))
        .catchError((e) {
      setState(() {
        isErrorInNearby = true;
      });
      messageDialog(ERROR, UNABLE_TO_LOAD_DATA_FORM_SERVER);
      return e;
    });

    print("API : " + response.request!.url.toString());

    final jsonResponse = jsonDecode(response.body);
    print(jsonResponse.toString());
    if (response.statusCode == 200 && jsonResponse['status'] == 1) {
      //print([0].name);
      if (mounted) {
        setState(() {
          lat = latitude.toString();
          lon = longitude.toString();
          nearbyDoctorsClass = NearbyDoctorsClass.fromJson(jsonResponse);
          print("Finished");
          list2.addAll(nearbyDoctorsClass!.data!.nearbyData!);
          nextUrl = nearbyDoctorsClass!.data!.nextPageUrl!;
          print(nextUrl);
          isNearbyLoading = false;
        });
      }
    } else {
      setState(() {
        isErrorInNearby = true;
      });
      messageDialog(ERROR, UNABLE_TO_LOAD_DATA_FORM_SERVER);
    }
  }

  int count = 0;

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
                    print("Status : ${status}");
                    if (!status.isGranted && s1 == PERMISSION_NOT_GRANTED) {
                      Map<Permission, PermissionStatus> statuses = await [
                        Permission.location,
                      ].request();
                      print(
                          "statuses  --:  ${statuses[Permission.location]!.isDenied}");
                      if (statuses[Permission.location]!.isGranted) {
                        _getLocationStart();
                        // setState(() {
                        //   isErrorInNearby = false;
                        // });
                        print("call this function _getLocationStart");
                      } else if (count == 0) {
                        _getLocationStart();
                        count++;
                        setState(() {});
                      }
                    }

//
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

  _loadMoreFunc() async {
    if (nextUrl != "null") {
      print('loading : $lat');
      print("$nextUrl&lat=${lat}&lon=${lon}");
      print("object   === $nextUrl&lat=${lat}&lon=${lon}");

      final response = await get(Uri.parse("$nextUrl&lat=${lat}&lon=${lon}"));

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        //print([0].name);
        setState(() {
          nearbyDoctorsClass = NearbyDoctorsClass.fromJson(jsonResponse);
          print("Finished");
          nextUrl = nearbyDoctorsClass!.data!.nextPageUrl!;
          print(nextUrl);
          list2.addAll(nearbyDoctorsClass!.data!.nearbyData!);
        });
      }
    }
  }
}
