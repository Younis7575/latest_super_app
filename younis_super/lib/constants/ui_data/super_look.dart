import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:google_fonts/google_fonts.dart';

/// The look of E Commerce and Eats: black page, dark grey bars, outlined cards with cut corners, green button.
/// Apps that build their own pages take their colours from here.
class SuperLook {
  static const page = Colors.black;
  static const bar = Color(0xFF212122);
  static const raised = Color(0xFF353C4C);
  static const line = Color(0xff5B5C63);
  static const text = Colors.white;
  static const faint = Color(0xFFA5A6AD);
  static const mark = Color(0xFFD9DAE0);
  static const green = Color(0xFF2FE0A6);

  static const cardShape = CutBorder(side: BorderSide(color: line, width: 1.2));
  static const smallShape = CutBorder(side: BorderSide(color: line, width: 1.2), cut: 9);

  /// The green button of the app, as the background of any Material button.
  static ButtonStyle get button => ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: const WidgetStatePropertyAll(Colors.black),
        iconColor: const WidgetStatePropertyAll(Colors.black),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
        textStyle: const WidgetStatePropertyAll(TextStyle(fontFamily: 'mainFont2', fontSize: 13)),
        backgroundBuilder: (_, states, child) => Opacity(
          opacity: states.contains(WidgetState.disabled) ? .4 : 1,
          child: DecoratedBox(
            decoration: const BoxDecoration(
                image: DecorationImage(image: AssetImage('assets/icon/pngbutton.png'), fit: BoxFit.fill)),
            child: child,
          ),
        ),
      );

  static ThemeData theme() {
    final font = GoogleFonts.nunito().fontFamily;
    final base = ThemeData(useMaterial3: true, brightness: Brightness.dark, fontFamily: font);
    final outlined = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
      foregroundColor: const WidgetStatePropertyAll(text),
      shape: const WidgetStatePropertyAll(CutBorder(cut: 12)),
      side: const WidgetStatePropertyAll(BorderSide(color: line, width: 1.2)),
    );
    return base.copyWith(
      colorScheme: const ColorScheme.dark(
        primary: mark,
        onPrimary: Colors.black,
        primaryContainer: bar,
        onPrimaryContainer: text,
        secondary: green,
        onSecondary: Colors.black,
        secondaryContainer: Color(0xFF35363B),
        onSecondaryContainer: text,
        surface: bar,
        onSurface: text,
        onSurfaceVariant: faint,
        outline: line,
        outlineVariant: line,
        error: Color(0xFFFF7A70),
      ),
      scaffoldBackgroundColor: page,
      canvasColor: bar,
      cardColor: bar,
      dividerColor: Colors.white12,
      hintColor: faint,
      iconTheme: const IconThemeData(color: text),
      appBarTheme: AppBarTheme(
        backgroundColor: bar,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: text),
        titleTextStyle: TextStyle(fontFamily: font, fontSize: 21, color: text),
      ),
      filledButtonTheme: FilledButtonThemeData(style: button),
      elevatedButtonTheme: ElevatedButtonThemeData(style: button),
      outlinedButtonTheme: OutlinedButtonThemeData(style: outlined),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: green)),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF353C4C), foregroundColor: text, shape: CutBorder(cut: 12)),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: page,
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        labelStyle: TextStyle(color: faint),
        floatingLabelStyle: TextStyle(color: faint),
        hintStyle: TextStyle(color: faint),
        prefixIconColor: text,
        suffixIconColor: text,
        border: CutInputBorder(),
        enabledBorder: CutInputBorder(),
        disabledBorder: CutInputBorder(borderSide: BorderSide(color: Color(0xFF3A3B40))),
        focusedBorder: CutInputBorder(borderSide: BorderSide(color: mark, width: 1.4)),
        errorBorder: CutInputBorder(borderSide: BorderSide(color: Color(0xFFFF7A70))),
        focusedErrorBorder: CutInputBorder(borderSide: BorderSide(color: Color(0xFFFF7A70), width: 1.4)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: page,
        selectedColor: mark,
        checkmarkColor: Colors.black,
        labelStyle: TextStyle(color: WidgetStateColor.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.black : text)),
        shape: smallShape,
        side: const BorderSide(color: line, width: 1.2),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bar,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? text : Colors.grey)),
        labelTextStyle: WidgetStateProperty.resolveWith((s) =>
            TextStyle(fontFamily: font, fontSize: 13, color: s.contains(WidgetState.selected) ? text : Colors.grey)),
      ),
      cardTheme: const CardThemeData(color: page, surfaceTintColor: Colors.transparent, elevation: 0, shape: cardShape),
      dialogTheme: const DialogThemeData(backgroundColor: bar, surfaceTintColor: Colors.transparent, shape: cardShape),
      popupMenuTheme: const PopupMenuThemeData(color: bar, surfaceTintColor: Colors.transparent, shape: cardShape),
      bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: bar, surfaceTintColor: Colors.transparent, showDragHandle: true, dragHandleColor: line),
      snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating, backgroundColor: Color(0xFF35363B), contentTextStyle: TextStyle(color: text)),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: green, linearTrackColor: Colors.white12),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.black : faint),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? green : page),
      ),
    );
  }
}
