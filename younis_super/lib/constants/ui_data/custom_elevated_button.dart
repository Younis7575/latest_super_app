// import 'package:flutter/material.dart';
// import 'package:fuodz/constants/ui_data/custom_glass_button.dart';
// import 'package:fuodz/constants/ui_data/custom_super_btn.dart';
// import 'package:fuodz/constants/ui_data/ui_bg.dart';

// class SuperButton extends StatelessWidget {
//   final String title;
//   final VoidCallback onPressed;

//   SuperButton({
//     required this.title,
//     required this.onPressed,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return CustomPaint(
//         painter: CustomSuperBTN(),
//       child: Container(
//         child: GestureDetector(
//             onTap: onPressed,
//             child: Container(
//                 width: 250,
//                 height: 50,
//                 alignment: Alignment.center,
//                 child: Text(
//                   title,
//                   style: TextStyle( fontSize: 14,
//                   fontFamily: 'mainFont2',
//                       color: Colors.black),
//                 ))),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SuperButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;

  SuperButton({
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 250,
        height: 50,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // SVG Background inside the button
            Image.asset(
              "assets/icon/pngbutton.png",  
              width: 250,
              height: 50,
              fit: BoxFit.cover,
            ),
            // Button Text
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontFamily: 'mainFont2',
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
