// import 'dart:ui';
// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:fuodz/Learning/utils/constants.dart';
// import 'package:fuodz/Learning/utils/route/route_constant.dart';

// import '../../utils/const_dimensions.dart';

// // Explore Page
// class ExplorePage extends StatelessWidget {
//   const ExplorePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: CustomScrollView(
//         slivers: [
//           SliverAppBar(
//             title: Padding(
//               padding: const EdgeInsets.fromLTRB(0, 12, 16, 4),
//               child: Text(
//                 "Explore",
//                 style: Theme.of(context)
//                     .textTheme
//                     .headlineLarge!
//                     .copyWith(fontWeight: FontWeight.bold, fontSize: 30.0),
//               ),
//             ),
//           ),
//           SliverList(
//             delegate: SliverChildBuilderDelegate(
//               (context, index) {
//                 return GestureDetector(
//                   onTap: () => Navigator.push(
//                     context,
//                     AppConstants.modules[index].route,
//                   ),
//                   child: Container(
//                     margin: const EdgeInsets.symmetric(
//                         horizontal: 24, vertical: 12),
//                     height: ConstantDimensions.heightExtraLarge * 4,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(16),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.2),
//                           spreadRadius: 2,
//                           blurRadius: 5,
//                           offset: const Offset(0, 3),
//                         ),
//                       ],
//                     ),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(16),
//                       child: Stack(
//                         fit: StackFit.expand,
//                         alignment: Alignment.center,
//                         children: [
//                           ImageFiltered(
//                             imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//                             child: Image.asset(
//                               AppConstants.modules[index].thumbnailPath,
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                           Positioned.fill(
//                             child: Align(
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     AppConstants.modules[index].name,
//                                     style: Theme.of(context)
//                                         .textTheme
//                                         .headlineMedium!
//                                         .copyWith(
//                                       color: Colors.white,
//                                       fontWeight: FontWeight.bold,
//                                       shadows: [
//                                         const Shadow(
//                                           color: Colors.black,
//                                           offset: Offset(2, 1),
//                                           blurRadius: 4,
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                   Text(
//                                     AppConstants.modules[index].description,
//                                     style: Theme.of(context)
//                                         .textTheme
//                                         .bodyMedium!
//                                         .copyWith(
//                                       color: Colors.white,
//                                       fontWeight: FontWeight.bold,
//                                       shadows: [
//                                         const Shadow(
//                                           color: Colors.black,
//                                           offset: Offset(2, 1),
//                                           blurRadius: 2,
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//               childCount: AppConstants.modules.length,
//             ),
//           ),
//           GestureDetector(
//             onTap: () {
//               Navigator.pushNamed(
//                 context,
//                 AllRoutesConstant.drawingboardRoute,
//               );
//             },
//             child: Container(
//               margin: const EdgeInsets.all(5.0),
//               padding: const EdgeInsets.all(8.0),
//               decoration: BoxDecoration(
//                 border: Border.all(color: Colors.black, width: 1.0),
//                 borderRadius: BorderRadius.circular(8.0),
//                 color: Colors.greenAccent,
//               ),
//               child: Row(
//                 children: [
//                   SizedBox(
//                     width: 50,
//                     height: 50,
//                     child: SvgPicture.asset(
//                       'assets/explore/drawing_board.svg',
//                     ),
//                   ),
//                   const SizedBox(width: 28.0),
//                   const Text(
//                     'Drawing Board',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 30.0,
//                       fontFamily: 'Comic',
//                       color: Colors.white,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

//             // GestureDetector(
//             //   onTap: () {
//             //     Navigator.pushNamed(context, '/quiz');
//             //   },
//             //   child: Container(
//             //     margin: const EdgeInsets.all(5.0),
//             //     padding: const EdgeInsets.all(8.0),
//             //     decoration: BoxDecoration(
//             //       border: Border.all(color: Colors.black, width: 1.0),
//             //       borderRadius: BorderRadius.circular(8.0),
//             //       color: Colors.blueAccent,
//             //     ),
//             //     child: Row(
//             //       children: [
//             //         SizedBox(
//             //           width: 50,
//             //           height: 50,
//             //           child: SvgPicture.asset('assets/explore/notebook.svg'),
//             //         ),
//             //         const SizedBox(width: 28.0),
//             //         const Text(
//             //           'Quiz',
//             //           style: TextStyle(
//             //             fontWeight: FontWeight.bold,
//             //             fontSize: 30.0,
//             //             fontFamily: 'Comic',
//             //             color: Colors.white,
//             //           ),
//             //         ),
//             //       ],
//             //     ),
//             //   ),
//             // ),

// import 'dart:ui';
// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/Learning/utils/constants.dart';
// import 'package:fuodz/Learning/utils/route/route_constant.dart';

// import '../../utils/const_dimensions.dart';

// // Explore Page using GetX
// class ExplorePage extends StatelessWidget {
//   const ExplorePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: CustomScrollView(
//         slivers: [
//           SliverAppBar(
//             backgroundColor: PaintColor.appBarColor,
//             title: Padding(
//               padding: const EdgeInsets.fromLTRB(0, 12, 16, 4),
//               child: Text(
//                 "Explore",
//                 style:TextStyle(color:PaintColor.textColor, fontWeight: FontWeight.bold, fontSize: 30.0),
//               ),
//             ),
//           ),
//           SliverList(
//             delegate: SliverChildBuilderDelegate(
//               (context, index) {
//                 return GestureDetector(
//                   onTap: () => Get.toNamed(AppConstants.modules[index].route as String),
//                   child: Container(
//                     margin: const EdgeInsets.symmetric(
//                         horizontal: 24, vertical: 12),
//                     height: ConstantDimensions.heightExtraLarge * 4,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(16),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.2),
//                           spreadRadius: 2,
//                           blurRadius: 5,
//                           offset: const Offset(0, 3),
//                         ),
//                       ],
//                     ),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(16),
//                       child: Stack(
//                         fit: StackFit.expand,
//                         alignment: Alignment.center,
//                         children: [
//                           ImageFiltered(
//                             imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//                             child: Image.asset(
//                               AppConstants.modules[index].thumbnailPath,
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                           Positioned.fill(
//                             child: Align(
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     AppConstants.modules[index].name,
//                                     style: Theme.of(context)
//                                         .textTheme
//                                         .headlineMedium!
//                                         .copyWith(
//                                       color: Colors.white,
//                                       fontWeight: FontWeight.bold,
//                                       shadows: [
//                                         const Shadow(
//                                           color: Colors.black,
//                                           offset: Offset(2, 1),
//                                           blurRadius: 4,
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                   Text(
//                                     AppConstants.modules[index].description,
//                                     style: Theme.of(context)
//                                         .textTheme
//                                         .bodyMedium!
//                                         .copyWith(
//                                       color: Colors.white,
//                                       fontWeight: FontWeight.bold,
//                                       shadows: [
//                                         const Shadow(
//                                           color: Colors.black,
//                                           offset: Offset(2, 1),
//                                           blurRadius: 2,
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//               childCount: AppConstants.modules.length,
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: GestureDetector(
//               onTap: () {
//                 Get.toNamed(AllRoutesConstant.drawingboardRoute);
//               },
//               child: Container(
//                 margin: const EdgeInsets.all(5.0),
//                 padding: const EdgeInsets.all(8.0),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.black, width: 1.0),
//                   borderRadius: BorderRadius.circular(8.0),
//                   color: Colors.greenAccent,
//                 ),
//                 child: Row(
//                   children: [
//                     SizedBox(
//                       width: 50,
//                       height: 50,
//                       child: SvgPicture.asset(
//                         'assets/explore/drawing_board.svg',
//                       ),
//                     ),
//                     const SizedBox(width: 28.0),
//                     const Text(
//                       'Drawing Board',
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 30.0,
//                         fontFamily: 'Comic',
//                         color: Colors.white,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:ui';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fuodz/constants/ui_data/custom_super_btn.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:get/get.dart';
import 'package:fuodz/Learning/utils/constants.dart';
import 'package:fuodz/Learning/pages/explore/drawingboard.dart';
  import 'package:fuodz/constants/ui_data/ui_color.dart';
import '../../utils/const_dimensions.dart';

// Explore Page using GetX with Scaffold and AppBar
class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: PaintColor.appBarColor,
        title: Padding(
          padding: const EdgeInsets.fromLTRB(0, 12, 16, 4),
          child: Text(
            "Explore",
            style:TextStyle(color: PaintColor.textColor, fontWeight: FontWeight.bold, fontSize: 30.0),
          ),
        ), 
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: AppConstants.modules.length + 1,
          itemBuilder: (context, index) {
            // Check if it's the last item for the "Drawing Board" button
            if (index == AppConstants.modules.length) {
              return GestureDetector(
                onTap: () {
                  Get.to(() => DrawingBoardPage());
                },
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                   decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/icon/pngbutton.png"),  
          fit: BoxFit.cover,  
        ),
      ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 50,
                            height: 50,
                            child: SvgPicture.asset(
                              'assets/explore/drawing_board.svg',
                            ),
                          ),
                          const SizedBox(width: 28.0),
                          const Text(
                            'Drawing Board',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 30.0,
                              fontFamily: 'Comic',
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            // Regular module items
            return GestureDetector(
              onTap: () {
                final route = AppConstants.modules[index].route;
                Get.to(() => Builder(builder: route.builder));
                // Get.to(()=>)
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: CutCard(
                  painter: RectangleCard(),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      margin:
                          const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      height: ConstantDimensions.heightExtraLarge * 4,
                      // decoration: BoxDecoration(
                        
                      //   borderRadius: BorderRadius.circular(16),
                      //   boxShadow: [
                      //     BoxShadow(
                      //       color: Colors.black.withOpacity(0.2),
                      //       spreadRadius: 2,
                      //       blurRadius: 5,
                      //       offset: const Offset(0, 3),
                      //     ),
                      //   ],
                      // ),
                      child: Stack(
                        fit: StackFit.expand,
                        alignment: Alignment.center,
                        children: [
                          ImageFiltered(
                            imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                            child: Image.asset(
                              AppConstants.modules[index].thumbnailPath,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned.fill(
                            child: Align(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppConstants.modules[index].name,
                                  style:TextStyle(color: PaintColor.textColor,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        const Shadow(
                                          color: Colors.black,
                                          offset: Offset(2, 1),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    AppConstants.modules[index].description,
                                    style:TextStyle(color: PaintColor.textColor,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        const Shadow(
                                          color: Colors.black,
                                          offset: Offset(2, 1),
                                          blurRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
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
      ),
    );
  }
}
