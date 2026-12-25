// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// import '../../utils/custom_color.dart';
// import '../../utils/dimensions.dart';
// import '../../utils/size.dart';
// import '../others/svg_icon.dart';

// // ignore: must_be_immutable
// class SelectGateWayButtonWidget extends StatelessWidget {
//   SelectGateWayButtonWidget(
//       {Key? key,
//       required this.value,
//       required this.groupValue,
//       required this.title,
//       required this.onChanged,
//       required this.icon})
//       : super(key: key);
//   final int value;
//   final int groupValue;
//   final String title;
//   final String icon;

//   void Function(int?)? onChanged;

//   @override
//   Widget build(BuildContext context) {
//     final values = value == groupValue;
//     return InkWell(
//         onTap: () {
//           bool selected = value != groupValue;
//           if (selected) {
//             onChanged!(value);
//           }
//         },
//         child: Container(
//           alignment: Alignment.center,
//           height: Dimensions.buttonHeight,
//           padding:
//               EdgeInsets.symmetric(horizontal: Dimensions.marginSize * 0.5),
//           decoration: BoxDecoration(
//               border: Border.all(
//                 width: 1.5,
//                 color:
//                     values ? CustomColor.primaryColor : CustomColor.borderColor,
//               ),
//               borderRadius: BorderRadius.circular(Dimensions.radius * 0.7),
//               color:
//                   values ? CustomColor.primaryColor : CustomColor.transparent),
//           child: Row(
//             children: [
//               CircleAvatar(
//                   radius: 18,
//                   backgroundColor: values
//                       ? CustomColor.whiteColor
//                       : CustomColor.primaryTextColor.withOpacity(0.2),
//                   child: SvgIcon(asset: icon, height: 20, width: 20)),
//               addHorizontalSpace(Dimensions.widthSize),
//               Text(
//                 '$title',
//                 style: GoogleFonts.poppins(
//                   color: values
//                       ? CustomColor.whiteColor
//                       : CustomColor.secondaryColor,
//                   fontSize: Dimensions.defaultTextSize,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ));
//   }
// }
