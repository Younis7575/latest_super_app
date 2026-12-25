// import 'dart:convert';
// import 'package:fuodz/constants/ui_data/custom_outline.dart';
// import 'package:fuodz/zocdoc/en.dart';
// import 'package:fuodz/zocdoc/modals/SpecialityClass.dart';
// import 'package:fuodz/zocdoc/views/SpecialityDoctorsScreen.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:http/http.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';
// import '../../constants/app_text_styles.dart';

// class SpecialityScreen extends StatefulWidget {
//   @override
//   _SpecialityScreenState createState() => _SpecialityScreenState();
// }

// class _SpecialityScreenState extends State<SpecialityScreen> {
//   SpecialityClass? specialityClass;
//   bool isLoading = true;
//   bool isErrorInLoading = false;
//   bool isLoadingMore = false;
//   ScrollController scrollController = ScrollController();
//   List<Speciality> list = [];
//   String? nextUrl = "";

//   getSpeciality() async {
//     setState(() {
//       isLoading = true;
//     });
//     print(Uri.parse("$SERVER_ADDRESS/getspeciality"));
//     final response =
//         await get(Uri.parse("$SERVER_ADDRESS/getspeciality")).catchError((e) {
//       setState(() {
//         isErrorInLoading = true;
//       });
//     });

//     print(response.request);

//     try {
//       if (response.statusCode == 200) {
//         final jsonResponse = jsonDecode(response.body);
//         specialityClass = SpecialityClass.fromJson(jsonResponse);
//         print(specialityClass!.data!.length);
//         setState(() {
//           list.addAll(specialityClass!.data!);
//           nextUrl = null; //specialityClass.data.links.last.url;
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         isErrorInLoading = true;
//       });
//     }
//   }

//   @override
//   void initState() {

//     super.initState();
//     getSpeciality();
//     scrollController.addListener(() {
//       print(scrollController.position.pixels);
//       if (scrollController.position.pixels ==
//           scrollController.position.maxScrollExtent) {
//         print("Loadmore");
//         //_loadMoreFunc();
//         if (nextUrl != null && !isLoadingMore) {
//           loadMore();
//         }
//       }
//     });
//   }

//   @override
//   void dispose() {
//     super.dispose();
//     scrollController.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: PaintColor.PaintBlue ,
//           title: Text(
//             SPECIALITY,
//             style: GoogleFonts.poppins(
//                 fontWeight: FontWeight.w600, color: WHITE, fontSize: 22),
//           ),
//         ),
//         body: Stack(
//           children: [
//             isErrorInLoading
//                 ? Container(

//                     child: Center(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.search_off_rounded,
//                             size: 100,
//                             color: LIGHT_GREY_TEXT,
//                           ),
//                           SizedBox(
//                             height: 20,
//                           ),
//                           Text(
//                             UNABLE_TO_LOAD_DATA_FORM_SERVER,
//                           )
//                         ],
//                       ),
//                     ),
//                   )
//                 : isLoading
//                     ? Container(
//                        width: double.infinity,
//                     height: double.infinity,
//                     decoration: BoxDecoration(
//                 image: DecorationImage(
//                   image: AssetImage("assets/background/my_image.png"),
//                   fit: BoxFit.cover,
//                 ),
//               ),
//                       child: Center(
//                           child: CircularProgressIndicator(),
//                         ),
//                     )
//                     : specialityList(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget specialityList() {
//     return SingleChildScrollView(
//       controller: scrollController,
//       child: Container(
//         decoration: BoxDecoration(
//                 image: DecorationImage(
//                   image: AssetImage("assets/background/my_image.png"),
//                   fit: BoxFit.cover,
//                 ),
//               ),
//         child: Column(
//           children: [
//             ListView.builder(
//               shrinkWrap: true,
//               physics: ClampingScrollPhysics(),
//               itemCount: list.length > 4 ? (list.length / 4).ceil() : 1,
//               itemBuilder: (context, i) {
//                 return Column(
//                   children: [
//                     GridView.count(
//                       padding: EdgeInsets.fromLTRB(10, 10, 10, 0),
//                       crossAxisCount: 2,
//                       shrinkWrap: true,
//                       crossAxisSpacing: 8,
//                       mainAxisSpacing: 8,
//                       physics: ClampingScrollPhysics(),
//                       children: List.generate(4, (index) {
//                         return InkWell(
//                           onTap: () {
//                             if (index + (i * 4) <= list.length - 1) {
//                               Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) => SpecialityDoctorsScreen(
//                                         list[index + (i * 4)].id.toString(), ""),
//                                   ));
//                             }
//                           },
//                           child: index + (i * 4) > list.length - 1
//                               ? Container()
//                               : CustomOutline(
//                                 size: const Size(150, 150),
//                 painter: PaintCard(context),
//                                   child: Stack(
//                                     children: [
//                                       Container(
//                                         padding:
//                                             EdgeInsets.only(left: 45, top: 25),
//                                         child: Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             Image.network(
//                                               list[index + (i * 4)].icon!,
//                                               height: 50,
//                                               width: 50,
//                                               //color: x,
//                                             ),
//                                             SizedBox(
//                                               height: 10,
//                                             ),
//                                             Text(
//                                               list[index + (i * 4)].name!,
//                                               style: AppTextStyle.head7TextStyle(
//                                                   context),
//                                               maxLines: 1,
//                                               overflow: TextOverflow.ellipsis,
//                                             ),
//                                             Text(
//                                               list[index + (i * 4)]
//                                                       .totalDoctors
//                                                       .toString() +
//                                                   " specialist",
//                                               style: AppTextStyle.head2TextStyle(
//                                                   context),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                         );
//                       }),
//                     ),
//                   ],
//                 );
//               },
//             ),
//             isLoadingMore
//                 ? Padding(
//                     padding: const EdgeInsets.all(20.0),
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                     ),
//                   )
//                 : Container(),
//           ],
//         ),
//       ),
//     );
//   }

//   loadMore() async {
//     if (nextUrl != null) {
//       print(isLoadingMore);
//       setState(() {
//         isLoadingMore = true;
//       });

//       print(nextUrl);

//       final response = await get(Uri.parse(nextUrl!));
//       if (response.statusCode == 200) {
//         final jsonResponse = jsonDecode(response.body);
//         specialityClass = SpecialityClass.fromJson(jsonResponse);
//         print(specialityClass!.data!.length);
//         setState(() {
//           nextUrl = jsonResponse["next_page_url"];
//           list.addAll(specialityClass!.data!);
//           print("-> Added to list");
//           isLoadingMore = false;
//         });
//       }
//     }
//   }
// }

import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/zocdoc/controllers/speciality_screen_controller.dart';
import 'package:fuodz/zocdoc/views/SpecialityDoctorsScreen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';

import '../../constants/ui_data/square_card.dart';

class SpecialityScreen extends StatelessWidget {
  final SpecialityController controller = Get.put(SpecialityController());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: PaintColor.bgColor,
        appBar: AppBar(
          backgroundColor: PaintColor.appBarColor,
          title: Text(
            'SPECIALITY',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyMedium!.color, fontSize: 22),
          ),
        ),
        body: Obx(() {
          if (controller.isErrorInLoading.value) {
            return Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 100,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 20),
                  Text('UNABLE TO LOAD DATA FROM SERVER'),
                ],
              ),
            );
          } else if (controller.isLoading.value) {
            return Center(child: CircularProgressIndicator());
          } else {
            return specialityList();
          }
        }),
      ),
    );
  }

  Widget specialityList() {
    return SingleChildScrollView(
      controller: controller.scrollController,
      child: Column(
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: ClampingScrollPhysics(),
            itemCount: controller.list.length > 4
                ? (controller.list.length / 4).ceil()
                : 1,
            itemBuilder: (context, i) {
              return Column(
                children: [
                  GridView.count(
                    padding: EdgeInsets.fromLTRB(10, 10, 10, 0),
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    physics: ClampingScrollPhysics(),
                    children: List.generate(4, (index) {
                      return InkWell(
                        onTap: () {
                          if (index + (i * 4) <= controller.list.length - 1) {
                            Get.to(() => SpecialityDoctorsScreen(
                                  controller.list[index + (i * 4)].id
                                      .toString(),
                                  "",
                                ));
                          }
                        },
                        child: index + (i * 4) > controller.list.length - 1
                            ? Container()
                            :  CutCard(
                              painter: SquareCard(),
                                child: Stack(
                                  children: [
                                    Container(
                                      padding:
                                          EdgeInsets.only(left: 45, top: 25),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Image.network(
                                            controller
                                                .list[index + (i * 4)].icon!,
                                            height: 50,
                                            width: 50,
                                          ),
                                          SizedBox(height: 10),
                                          Text(
                                            controller
                                                .list[index + (i * 4)].name!,
                                            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            "${controller.list[index + (i * 4)].totalDoctors} specialist",
                                            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
          controller.isLoadingMore.value
              ? Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Container(),
        ],
      ),
    );
  }
}
