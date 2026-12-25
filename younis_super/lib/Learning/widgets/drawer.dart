// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:fuodz/Learning/new/PartLearn.dart';
// import 'package:fuodz/Learning/pages/modules/atoz.dart';
// import 'package:fuodz/Learning/pages/modules/occupation.dart';
// import 'package:fuodz/Learning/pages/modules/planets.dart';
// import 'package:fuodz/Learning/pages/modules/seasons.dart';
// import 'package:fuodz/Learning/pages/modules/shapes.dart';
// import 'package:fuodz/Learning/utils/route/route_constant.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';
// import 'package:get/get.dart'; 

// class MyDrawer extends StatelessWidget {
//   const MyDrawer({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       backgroundColor: PaintColor.appBarColor,
//       child: SafeArea(
//         child: SingleChildScrollView(
//           child: Container(
//             color: PaintColor.appBarColor,
//             child: Column(
//               children: [
//                 DrawerHeader(
//                   padding: const EdgeInsets.all(0),
//                   decoration:
//                       BoxDecoration(color:PaintColor.bgColor,),
//                   child: UserAccountsDrawerHeader(
//                     margin: const EdgeInsets.all(0),
//                     decoration:
//                         BoxDecoration(color: PaintColor.bgColor,),
//                     accountName: Text(
//                       "Learning App", 
//                       style:TextStyle(fontWeight: FontWeight.bold,color: PaintColor.textColor,),
//                     ),
//                     accountEmail: Text(
//                       " ",
//                       style: Theme.of(context).textTheme.bodyLarge,
//                     ),
//                     currentAccountPicture: const CircleAvatar(
//                       backgroundImage: AssetImage("assets/images/dp.png"),
//                     ),
//                   ),
//                 ),  
//                 _buildListTile(
//                   icon: Icons.cloud,
//                   title: "Seasons",
//                   onTap: () { 
//                     Get.to(()=>SeasonsPage());
//                   },
//                   context: context,
//                 ),  
//                 _buildListTile(
//                   icon: Icons.work,
//                   title: "Occupations",
//                   onTap: () {
//                     Get.to(()=>OccupationPage()); 
//                   },
//                   context: context,
//                 ), 
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildListTile({
//     required BuildContext context,
//     required IconData icon,
//     required String title,
//     required VoidCallback onTap,
//   }) {
//     return ListTile(
//       leading: Icon(icon),
//       title: Text(
//         title,
//         style: Theme.of(context).textTheme.bodyLarge,
//       ),
//       onTap: onTap,
//     );
//   }

//   // Widget _buildListTileSVG({
//   //   required BuildContext context,
//   //   required String icon,
//   //   required String title,
//   //   required VoidCallback onTap,
//   // }) {
//   //   return ListTile(
//   //     leading: SvgPicture.asset(
//   //       icon,
//   //       width: 24,
//   //       height: 24,
//   //     ),
//   //     title: Text(
//   //       title,
//   //       style: Theme.of(context).textTheme.bodyLarge,
//   //     ),
//   //     onTap: onTap,
//   //   );
//   // }
// }
