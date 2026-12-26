import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  //
  ThemeData lightTheme() {
    return ThemeData(
      fontFamily: GoogleFonts.nunito().fontFamily,
      primaryColor: AppColor.primaryColor,
      primaryColorDark: AppColor.primaryColorDark,
      textSelectionTheme: TextSelectionThemeData(
        selectionColor: Colors.grey,
        cursorColor: AppColor.cursorColor,
      ),
      cardColor: Colors.black,
      // All text here is light on dark, so boxes and icons follow it.
      iconTheme: IconThemeData(color: Colors.white),
      textTheme: TextTheme(
        bodySmall: TextStyle(color: Colors.grey[50]),
        displaySmall: TextStyle(color: Colors.grey[50]),
        bodyMedium: TextStyle(color: Colors.grey[50]),
        // displaySmall: TextStyle(color: Colors.grey[50]),
        bodyLarge: TextStyle(color: Colors.grey[50]),
      ),
      appBarTheme: AppBarTheme(iconTheme: IconThemeData(color: Colors.white)),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: SuperLook.raised, foregroundColor: Colors.white),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: SuperLook.green),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: SuperLook.green)),
      checkboxTheme: CheckboxThemeData(
        side: BorderSide(color: Colors.grey, width: 2),
      ),
      // brightness: Brightness.light,
      // CUSTOMIZE showDatePicker Colors
      // Current Flutter ignores dialogBackgroundColor.
      dialogTheme: DialogThemeData(backgroundColor: Colors.black),
      buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
      highlightColor: Colors.grey[400], colorScheme: ColorScheme.light(
        primary: AppColor.primaryColor,
        secondary: AppColor.primaryColor,
        brightness: Brightness.light,
      ).copyWith(
          primary: AppColor.primaryMaterialColor, background: Color(0xFF212122)),
    );
  }

  ThemeData darkTheme() {
    return ThemeData(
      appBarTheme: AppBarTheme(iconTheme: IconThemeData(color: Colors.white)),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: SuperLook.raised, foregroundColor: Colors.white),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: SuperLook.green),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: SuperLook.green)),
      checkboxTheme: CheckboxThemeData(
        side: BorderSide(color: Colors.grey, width: 2),
      ),
      // fontFamily: GoogleFonts.iBMPlexSerif().fontFamily,
      // fontFamily: GoogleFonts.krub().fontFamily,
      // fontFamily: GoogleFonts.roboto().fontFamily,
      fontFamily: GoogleFonts.nunito().fontFamily,
      // fontFamily: GoogleFonts.jetBrainsMono().fontFamily,
      primaryColor: AppColor.primaryColor,
      primaryColorDark: AppColor.primaryColorDark,
      textSelectionTheme: TextSelectionThemeData(
        selectionColor: Colors.grey,
        cursorColor: AppColor.cursorColor,
      ),
      // backgroundColor: Colors.grey[850],
      cardColor: Colors.grey[800],
      textTheme: TextTheme(
        displaySmall: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white),
        bodyLarge: TextStyle(color: Colors.white),
      ),
      // dropdownMenuTheme: DropdownMenuThemeData(menuStyle: MenuStyle(backgroundColor: Colors.black)),
      canvasColor: Colors.black,
      // Current Flutter no longer takes the dialog colour from `background` below.
      dialogTheme: DialogThemeData(backgroundColor: Colors.grey[850]),
      colorScheme: ColorScheme.fromSwatch()
          .copyWith(
            primary: AppColor.primaryColor,
            secondary: AppColor.primaryColor,
            brightness: Brightness.dark,
          )
          .copyWith(
            primary: AppColor.primaryMaterialColor,
            background: Colors.grey[850],
          ),
    );
  }
}
