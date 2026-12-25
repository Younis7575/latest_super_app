import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyle {
  // This is Heading text Style
  static TextStyle head1TextStyle(
    BuildContext context, {
    Color color = Colors.white,
    FontWeight fontWeight = FontWeight.w800,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: textColor,
    );
  }

  // This is Sub Heading text Style
  static TextStyle head2TextStyle(
    BuildContext context, {
    Color color = Colors.white,
    FontWeight fontWeight = FontWeight.w800,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
      fontSize: 12,
      // fontWeight: FontWeight.bold,
      color: textColor,
    );
  }

  // This is small text text Style
  static TextStyle head3TextStyle(
    BuildContext context, {
    Color color = Colors.white,
    // FontWeight fontWeight = FontWeight.w800,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
      fontSize: 10,
      // fontWeight: FontWeight.bold,
      color: textColor,
    );
  }

  // This is country name Style
  static TextStyle head4TextStyle(
    BuildContext context, {
    Color color = Colors.white,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
      color: textColor,
    );
  }

  // This is side text text Style
  static TextStyle head5TextStyle(
    BuildContext context, {
    Color color = Colors.white,
    // FontWeight fontWeight = FontWeight.w800,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
      fontSize: 16,
      // fontWeight: FontWeight.bold,
      color: textColor,
    );
  }

  static TextStyle head6TextStyle(
    BuildContext context, {
    Color color = Colors.white,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
      fontSize: 8,
      color: textColor,
    );
  }

  static TextStyle head7TextStyle(
    BuildContext context, {
    Color color = Colors.white,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
        fontSize: 14, color: textColor, decoration: TextDecoration.none);
  }

  static TextStyle head8TextStyle(
    BuildContext context, {
    Color color = Colors.white,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
      fontSize: 22,
      color: textColor,
    );
  }

  static TextStyle head9TextStyle(
    BuildContext context, {
    Color color = Colors.white,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
      fontSize: 20,
      color: textColor,
    );
  }

  static TextStyle head10TextStyle(
    BuildContext context, {
    Color color = Colors.white,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
        fontSize: 24, color: textColor, decoration: TextDecoration.none);
  }

  static TextStyle head11TextStyle(
    BuildContext context, {
    Color color = Colors.white,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
        fontSize: 28, color: textColor, decoration: TextDecoration.none);
  }

  static TextStyle head12TextStyle(
    BuildContext context, {
    Color color = Colors.white,
  }) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : color;
    return GoogleFonts.nunito(
        fontSize: 16, color: textColor, decoration: TextDecoration.none);
  }

  //Text Sized
  static TextStyle headerTitleTextStyle({
    Color color = Colors.white,
    FontWeight fontWeight = FontWeight.w800,
  }) {
    return GoogleFonts.nunito(
      fontSize: 38,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle subTitleTitleTextStyle({
    Color color = Colors.black,
    FontWeight fontWeight = FontWeight.w800,
  }) {
    return GoogleFonts.nunito(
      fontSize: 28,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle h0TitleTextStyle({
    Color color = Colors.black,
    FontWeight fontWeight = FontWeight.w800,
  }) {
    return GoogleFonts.nunito(
      fontSize: 30,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle h1TitleTextStyle({
    Color color = Colors.black,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.nunito(
      fontSize: 24,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle h2TitleTextStyle({
    Color color = Colors.black,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.nunito(
        fontSize: 22, fontWeight: fontWeight, color: color);
  }

  static TextStyle h3TitleTextStyle({
    Color color = Colors.black,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return GoogleFonts.nunito(
      fontSize: 18,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle h4TitleTextStyle({
    Color color = Colors.black,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return GoogleFonts.nunito(
        fontSize: 15, fontWeight: fontWeight, color: color);
  }

  static TextStyle h5TitleTextStyle(
      {Color color = Colors.black, FontWeight fontWeight = FontWeight.w400}) {
    return GoogleFonts.nunito(
        fontSize: 13, fontWeight: fontWeight, color: color);
  }

  static TextStyle h6TitleTextStyle(
      {Color color = Colors.black, FontWeight fontWeight = FontWeight.w300}) {
    return GoogleFonts.nunito(
        fontSize: 11, fontWeight: fontWeight, color: color);
  }
}



//
// // Example usage:
// class MyWidget extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Text(
//       'Hello, World!',
//       style: AppTextStyle.subTitleTitleTextStyle(context),
//     );
//   }
// }

