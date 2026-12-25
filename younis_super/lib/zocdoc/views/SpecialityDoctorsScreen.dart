// import 'dart:convert';
// import 'dart:io';
// import 'package:fuodz/zocdoc/en.dart';
// import 'package:fuodz/zocdoc/modals/SpecialityDoctorClass.dart';
// import 'package:fuodz/zocdoc/views/DetailsPage.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart';
// import 'package:permission_handler/permission_handler.dart';
// import '../../constants/app_text_styles.dart';

// class SpecialityDoctorsScreen extends StatefulWidget {
//   String id;
//   String? name;
//   SpecialityDoctorsScreen(this.id, this.name);

//   @override
//   _SpecialityDoctorsScreenState createState() =>
//       _SpecialityDoctorsScreenState();
// }

// class _SpecialityDoctorsScreenState extends State<SpecialityDoctorsScreen> {
//   bool isErrorInNearby = false;
//   bool isNearbyLoading = true;
//   List<DoctorData> list = [];
//   bool isLoadingMore = false;
//   String nextUrl = "";
//   double? lat;
//   double? long;
//   bool isErrorInLoading = false;
//   SpecialityDoctorsClass? specialityDoctorsClass;
//   ScrollController _scrollController = ScrollController();

//   @override
//   void initState() {
//     super.initState();
//     _getLocationStart();

//     _scrollController.addListener(() {
//       //print(_scrollController.position.pixels);
//       if (_scrollController.position.pixels ==
//               _scrollController.position.maxScrollExtent &&
//           !isLoadingMore) {
//         print("Loadmore");
//         _loadMoreFunc();
//       }
//     });
//   }

//   @override
//   void dispose() {
//     super.dispose();
//     _scrollController.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         appBar: AppBar(
//           leading: Container(),
//           flexibleSpace: header(),
//         ),
//         body: isErrorInLoading
//             ? Container(
//                 child: Center(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.search_off_rounded,
//                         size: 100,
//                         color: LIGHT_GREY_TEXT,
//                       ),
//                       SizedBox(
//                         height: 20,
//                       ),
//                       Text(
//                         UNABLE_TO_LOAD_DATA_FORM_SERVER,
//                       )
//                     ],
//                   ),
//                 ),
//               )
//             : SingleChildScrollView(
//                 controller: _scrollController, child: nearByDoctors()),
//       ),
//     );
//   }

//   Widget header() {
//     return Stack(
//       children: [
//         Container(
//           height: 60,
//           color: Theme.of(context).cardColor,
//           child: Row(
//             children: [
//               SizedBox(
//                 width: 15,
//               ),
//               InkWell(
//                 onTap: () {
//                   Navigator.pop(context);
//                 },
//                 child: Icon(Icons.arrow_back, color: Colors.white),
//               ),
//               SizedBox(
//                 width: 10,
//               ),
//               Flexible(
//                 child: Text(
//                   widget.name.toString() + " " + NEARBY_DOCTORS,
//                   style: TextStyle(
//                     color: Theme.of(context).textTheme.bodyMedium!.color,
//                     fontSize: 22,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               )
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget nearByDoctors() {
//     return Container(
//       margin: EdgeInsets.fromLTRB(16, 0, 16, 5),
//       child: Column(
//         children: [
//           SizedBox(
//             height: 10,
//           ),
//           isNearbyLoading
//               ? Container(
//                   height: MediaQuery.of(context).size.height - 80,
//                   child: Center(
//                     child: CircularProgressIndicator(),
//                   ),
//                 )
//               : list == 0
//                   ? isErrorInNearby
//                       ? Container(
//                           child: Center(
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 SizedBox(
//                                   height: 30,
//                                 ),
//                                 Text(
//                                   TURN_ON_LOCATION_AND_RETRY,
//                                   style: AppTextStyle.head2TextStyle(context),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         )
//                       : Center(
//                           child: CircularProgressIndicator(
//                             valueColor: AlwaysStoppedAnimation(
//                                 Theme.of(context).hintColor),
//                             strokeWidth: 2,
//                           ),
//                         )
//                   : GridView.builder(
//                       shrinkWrap: true,
//                       physics: ClampingScrollPhysics(),
//                       gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
//                           maxCrossAxisExtent: 200,
//                           childAspectRatio: 0.75,
//                           crossAxisSpacing: 10,
//                           mainAxisSpacing: 10),
//                       itemCount: list.length,
//                       itemBuilder: (BuildContext ctx, index) {
//                         return nearByGridWidget(
//                           list[index].image,
//                           list[index].name,
//                           list[index].departmentName,
//                           list[index].id,
//                         );
//                       }),
//           isLoadingMore
//               ? Padding(
//                   padding: const EdgeInsets.all(30.0),
//                   child: CircularProgressIndicator(),
//                 )
//               : Container()
//         ],
//       ),
//     );
//   }

//   Widget nearByGridWidget(img, name, dept, id) {
//     return InkWell(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => DetailsPage(id.toString())),
//         );
//       },
//       child: Container(
//         decoration: BoxDecoration(
//           color: Theme.of(context).cardColor,
//         ),
//         padding: EdgeInsets.fromLTRB(10, 10, 10, 20),
//         child: Column(
//           children: [
//             Expanded(
//               child: CachedNetworkImage(
//                 imageUrl: img,
//                 fit: BoxFit.cover,
//                 width: 250,
//                 placeholder: (context, url) => Container(
//                   color: Theme.of(context).primaryColorLight,
//                   child: Center(
//                     child: Image.asset(
//                       "assets/images/user_unactive.png",
//                       height: 50,
//                       width: 50,
//                     ),
//                   ),
//                 ),
//                 errorWidget: (context, url, err) => Container(
//                   color: Theme.of(context).primaryColorLight,
//                   child: Center(
//                     child: Image.asset(
//                       "assets/images/user_unactive.png",
//                       height: 50,
//                       width: 50,
//                     ),
//                   ),
//                   //child: Padding(
//                   //   padding: const EdgeInsets.all(20.0),
//                   // )
//                   //
//                 ),
//               ),
//             ),

//             SizedBox(
//               height: 10,
//             ),
//             Text(name,
//                 style: TextStyle(
//                     color: Theme.of(context).textTheme.bodyMedium!.color)),
//             Text(dept,
//                 style: TextStyle(
//                     color: Theme.of(context).textTheme.bodyMedium!.color)),
//           ],
//         ),
//       ),
//     );
//   }

//   void _getLocationStart() async {
//     setState(() {
//       isNearbyLoading = true;
//       isErrorInLoading = false;
//     });
//     if (Platform.isAndroid) {
//     } else {

//       final response = await get(Uri.parse(
//           "$SERVER_ADDRESS/getlistofdoctorbyspecialty?department_id=${widget.id}&lat=${0.0}&lon=${0.0}"));
//       if (response.statusCode == 200) {
//         final jsonResponse = jsonDecode(response.body);
//         print("Responce : ${response.body}");
//         print("Body : ${jsonResponse.body}");
//         print("Status Code : ${response.statusCode}");
//         //print([0].name);
//         setState(() {
//           lat = 0.0;
//           long = 0.0;
//           specialityDoctorsClass =
//               SpecialityDoctorsClass.fromJson(jsonResponse);
//           print("Finished");
//           if (specialityDoctorsClass!.data != null) {
//             nextUrl = specialityDoctorsClass!.data!.nextPageUrl!;
//             print(nextUrl);
//             list.addAll(specialityDoctorsClass!.data!.doctorData!);
//           }
//           isNearbyLoading = false;
//         });
//       }
//     }
//   }

//   Future<bool?> _loadMoreFunc() async {
//     if (nextUrl != "null") {
//       print('loading');
//       setState(() {
//         isLoadingMore = true;
//       });
//       final response = await get(
//           Uri.parse("$nextUrl&department_id=${widget.id}&lat=$lat&lon=$long"));
//       if (response.statusCode == 200) {
//         final jsonResponse = jsonDecode(response.body);
//          print("Responce : ${response.body}");
//         print("Body : ${jsonResponse.body}");
//         print("Status Code : ${response.statusCode}");
//         //print([0].name);
//         setState(() {
//           specialityDoctorsClass =
//               SpecialityDoctorsClass.fromJson(jsonResponse);
//           print("Finished");
//           nextUrl = specialityDoctorsClass!.data!.nextPageUrl!;
//           print(nextUrl);
//           list.addAll(specialityDoctorsClass!.data!.doctorData!);
//           isLoadingMore = false;
//         });
//       }
//     }
//     return null;
//   }

//   messageDialog(String s1, String s2) {
//     return showDialog(
//         context: context,
//         builder: (context) {
//           return AlertDialog(
//             title: Text(s1, style: Theme.of(context).textTheme.bodyLarge),
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   s2,
//                   style: Theme.of(context).textTheme.bodyLarge,
//                 )
//               ],
//             ),
//             actions: [
//               TextButton(
//                   onPressed: () async {
//                     var status = await Permission.location.status;
//                     if (!status.isGranted) {
//                       print(
//                           "status.isPermanentlyDenied ${status.isPermanentlyDenied}");
//                       if (status.isPermanentlyDenied == false) {
//                         _getLocationStart();
//                       }
//                       // We didn't ask for permission yet or the permission has been denied before but not permanently.
//                     }
//                     Navigator.pop(context);
//                   },
//                   style: TextButton.styleFrom(
//                     backgroundColor: Theme.of(context).primaryColor,
//                   ),
//                   // color: Theme.of(context).primaryColor,
//                   child:
//                       Text(OK, style: Theme.of(context).textTheme.bodyLarge)),
//             ],
//           );
//         });
//   }
// }

import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:convert'; 
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/SpecialityDoctorClass.dart';
import 'package:fuodz/zocdoc/views/DetailsPage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart'; 

class SpecialityDoctorsScreen extends StatefulWidget {
  String id;
  String? name;
  SpecialityDoctorsScreen(this.id, this.name);

  @override
  _SpecialityDoctorsScreenState createState() =>
      _SpecialityDoctorsScreenState();
}

class _SpecialityDoctorsScreenState extends State<SpecialityDoctorsScreen> {
  bool isErrorInNearby = false;
  bool isNearbyLoading = true;
  List<DoctorData> list = [];
  bool isLoadingMore = false;
  String nextUrl = "";
  double? lat;
  double? long;
  bool isErrorInLoading = false;
  SpecialityDoctorsClass? specialityDoctorsClass;
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _getLocationStart();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
              _scrollController.position.maxScrollExtent &&
          !isLoadingMore) {
        print("Loadmore");
        _loadMoreFunc();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
            ? Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 100,
                      color: LIGHT_GREY_TEXT,
                    ),
                    SizedBox(height: 20),
                    Text(UNABLE_TO_LOAD_DATA_FORM_SERVER)
                  ],
                ),
              )
            : SingleChildScrollView(
                controller: _scrollController,
                child: nearByDoctors(),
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
              SizedBox(width: 15),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Icon(Icons.arrow_back, color: Colors.white),
              ),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  widget.name.toString() + " " + NEARBY_DOCTORS,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium!.color,
                    fontSize: 22,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget nearByDoctors() {
    if (list.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: isNearbyLoading
              ? CircularProgressIndicator()
              : Text('No doctors here yet', style: TextStyle(color: PaintColor.textColor)),
        ),
      );
    }
    return GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            childAspectRatio: 0.75,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10),
        itemCount: list.length,
        itemBuilder: (BuildContext ctx, index) {
          return nearByGridWidget(
            list[index].image,
            list[index].name,
            list[index].departmentName,
            list[index].id,
          );
        });
  }

  Widget nearByGridWidget(img, name, dept, id) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailsPage(id.toString())),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CutCard(
          painter: SquareCard(),
          child: Container( 
            padding: EdgeInsets.fromLTRB(10, 10, 10, 20),
            child: Column(
              children: [
                Expanded(
                  child: CachedNetworkImage(
                    imageUrl: '$img',
                    fit: BoxFit.cover,
                    width: 250,
                    errorWidget: (context, url, err) => Icon(Icons.person, size: 60, color: Colors.white54),
                  ),
                ),
                SizedBox(height: 10),
                Text(name,
                    style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium!.color)),
                Text(dept,
                    style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium!.color)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _getLocationStart() async {
    setState(() {
      isNearbyLoading = true;
      isErrorInLoading = false;
    });

    // Handle both Android and iOS cases
    try {
      final response = await get(Uri.parse(
          "$SERVER_ADDRESS/getlistofdoctorbyspecialty?department_id=${widget.id}&lat=${0.0}&lon=${0.0}"));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        setState(() {
          lat = 0.0;
          long = 0.0;
          specialityDoctorsClass =
              SpecialityDoctorsClass.fromJson(jsonResponse);
          if (specialityDoctorsClass!.data != null) {
            nextUrl = specialityDoctorsClass!.data!.nextPageUrl!;
            list.addAll(specialityDoctorsClass!.data!.doctorData!);
          }
          isNearbyLoading = false;
        });
      } 
      else {
        setState(() {
          isNearbyLoading = false;
          isErrorInLoading = true;
        });
      }
    } catch (e) {
      setState(() {
        isNearbyLoading = false;
        isErrorInLoading = true;
      });
    }
  }

  Future<bool?> _loadMoreFunc() async {
    if (nextUrl != "null") {
      print('loading');
      setState(() {
        isLoadingMore = true;
      });
      final response = await get(
          Uri.parse("$nextUrl&department_id=${widget.id}&lat=$lat&lon=$long"));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        setState(() {
          specialityDoctorsClass =
              SpecialityDoctorsClass.fromJson(jsonResponse);
          nextUrl = specialityDoctorsClass!.data!.nextPageUrl!;
          list.addAll(specialityDoctorsClass!.data!.doctorData!);
          isLoadingMore = false;
        });
      } else {
        setState(() {
          isLoadingMore = false;
        });
      }
    }
  }
}
